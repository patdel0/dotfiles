;;; java-tests.el -*- lexical-binding: t; -*-

(after! lsp-java
  (require 'dap-java)
  (unless (file-readable-p dap-java-test-runner)
    (let ((installed (expand-file-name
                      "test-runner/junit-platform-console-standalone.jar"
                      lsp-java-server-install-dir))
          (cached (expand-file-name
                   "~/.m2/repository/org/junit/platform/junit-platform-console-standalone/1.9.0/junit-platform-console-standalone-1.9.0.jar")))
      (setq dap-java-test-runner
            (or (seq-find #'file-readable-p (list installed cached)) installed)))))

(set-popup-rule! "^\\*Java tests\\*$"
  :side 'right :size 0.5 :select nil :quit nil :ttl nil)

(defun patdel0--java-test-selector (method-at-point)
  "Return the Surefire selector for the class or METHOD-AT-POINT."
  (let ((class (string-remove-prefix "." (dap-java-test-class))))
    (if (not method-at-point)
        class
      (let ((symbols (lsp--symbols->document-symbols-hierarchy
                      (lsp--get-document-symbols))))
        ;; The qualified class above already includes the outermost class.
        (concat class
                (mapconcat
                 (lambda (symbol)
                   (pcase (lsp:document-symbol-kind symbol)
                     ((pred (= lsp/symbol-kind-class))
                      (concat "$" (lsp:document-symbol-name symbol)))
                     ((pred (= lsp/symbol-kind-method))
                      (concat "#" (lsp-region-text
                                   (lsp:document-symbol-selection-range symbol))))
                     (_ "")))
                 (cdr symbols) ""))))))

(defun patdel0--java-run-test (method-at-point)
  "Run the current Java test class, or select a method with METHOD-AT-POINT."
  (require 'dap-java)
  (if-let* ((root (locate-dominating-file default-directory "pom.xml")))
      (let ((default-directory root))
        (when (process-live-p (get-buffer-process "*Java tests*"))
          (user-error "Java tests are already running (C-c C-k in *Java tests* to stop)"))
        (require 'compile)
        (compilation-start
         (format "exec mvn %s test"
                 (shell-quote-argument
                  (concat "-Dtest=" (patdel0--java-test-selector method-at-point))))
         nil (lambda (_) "*Java tests*")))
    (if method-at-point
        (dap-java-run-test-method)
      (dap-java-run-test-class))))

(defun patdel0/java-run-test-method ()
  "Run the Java test at point."
  (interactive)
  (patdel0--java-run-test t))

(defun patdel0/java-run-test-class ()
  "Run the current Java test class."
  (interactive)
  (patdel0--java-run-test nil))
