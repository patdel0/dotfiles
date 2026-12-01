(use-package! dotenv
  :config
  ;; Load .env from ~/code/github.com/dotfiles/.env on startup
  ;; The trailing t is `override': dotenv skips any key that is already set,
  ;; and Doom's generated env file (~/.config/emacs/.local/etc/init.d/) can
  ;; pre-define these as empty strings, which counts as "already set".
  (dotenv-update-project-env "~/code/github.com/dotfiles/" t)

  (add-hook 'projectile-after-switch-project-hook
            (lambda ()
              "Loading project-specific .env..."
              (dotenv-update-project-env (projectile-project-root) t))))

(add-hook! 'lsp-mode-hook #'lsp-lens-mode)
(add-hook! 'java-mode-hook #'lsp-java-boot-lens-mode)
(add-hook! 'java-mode-hook #'lsp-deferred)

(with-eval-after-load 'lsp-java-boot
  (define-advice lsp-java-boot--ls-command (:filter-return (cmd) add-opens)
    (let ((jar-tail (member "-jar" cmd)))
      (append (seq-take-while (lambda (arg) (not (equal arg "-jar"))) cmd)
              '("--add-opens=java.base/java.lang=ALL-UNNAMED")
              jar-tail))))

(setq lsp-modeline-code-actions-enable nil)

(after! lsp-java
  (add-to-list 'lsp-java-vmargs "-Djava.util.concurrent.ForkJoinPool.common.parallelism=64")
  ;; JDTLS defaults to Eclipse formatter settings; match the project's width.
  (setq lsp-java-format-tab-size (lambda () 2)
        lsp-java-format-insert-spaces (lambda () t)))

(set-formatter! 'google-java-format
  (list (expand-file-name "bin/google-java-format" doom-user-dir)
        "--skip-reflowing-long-strings" "-")
  :modes '(java-mode java-ts-mode))

;; Keep Apheleia's formatter selected when LSP connects.
(setq-hook! '(java-mode-hook java-ts-mode-hook)
  apheleia-formatter 'google-java-format)

(map! :leader "d t" #'dap-breakpoint-toggle :desc "Debugger toggle breakpoint")
(map! :leader "d s" #'dap-debug :desc "Debugger start")
(map! :leader "d r" #'dap-debug-restart :desc "Debugger restart")
(map! :leader "d d" #'dap-disconnect :desc "Debugger disconnect")
(map! :leader "d n" #'dap-next :desc "Debugger next")
(map! :leader "d o" #'dap-step-out :desc "Debugger step over")
(map! :leader "d i" #'dap-step-in :desc "Debugger step in")
(map! :leader "d l" #'dap-locals :desc "Debugger locals")
(map! :leader "d e a" #'dap-ui-expressions-add :desc "Debugger Expression Add")
(map! :leader "d e l" #'dap-ui-expressions :desc "Debugger Expression list")
(map! :leader "d e r" #'dap-ui-expressions-remove :desc "Debugger Expression Remove")
(map! :leader "d b b" #'dap-ui-breakpoints-browse :desc "Debugger Breakpoints Browse")
(map! :leader "d b c" #'dap-breakpoint-delete-all :desc "Debugger Breakpoint Clear")

(load! "lisp/java-tests")

(map! :leader
      (:prefix ("j" . "Java")
       (:prefix ("t" . "Tests")
        :desc "Run test method"    "m" #'patdel0/java-run-test-method
        :desc "Run test class"     "c" #'patdel0/java-run-test-class
        :desc "Debug test method"  "d" #'dap-java-debug-test-method
        :desc "Debug test class"   "D" #'dap-java-debug-test-class)))

(defun patdel0/java-eshell()
  (interactive)
  (let ((file buffer-file-name)
        (buf (get-buffer-create "*eshell-java*")))
    (pop-to-buffer buf)
    (unless (eq major-mode 'eshell-mode)
      (eshell-mode))
    ;; move to end before inserting
    (goto-char (point-max))
    (insert (format "java %s" file))
    (eshell-send-input)))

(map! :leader "j e" #'patdel0/java-eshell :desc "[J]ava [e]xecute code")

(setenv "NVM_DIR" (expand-file-name "~/.nvm"))
(let ((node-path (concat (getenv "NVM_DIR") "/versions/node/v25.2.1/bin")))
  (setenv "PATH" (concat node-path ":" (getenv "PATH")))
  (setq exec-path (cons node-path exec-path)))



(setq lsp-clients-typescript-prefer-use-project-ts-server t)

(setq typescript-ts-mode-indent-offset 2)

;; Keep Emacs indentation and LSP formatting on the project's two-space,
;; spaces-only convention.
(defun patdel0-typescript-indentation-style-h ()
  (setq-local indent-tabs-mode nil
              tab-width 2))
(add-hook 'typescript-ts-mode-hook #'patdel0-typescript-indentation-style-h)
(add-hook 'tsx-ts-mode-hook #'patdel0-typescript-indentation-style-h)

(with-eval-after-load 'lsp-mode
  (add-to-list 'lsp--formatting-indent-alist
               '(tsx-ts-mode . typescript-ts-mode-indent-offset)))

(defun patdel0-java-indentation-style-h ()
  (setq-local indent-tabs-mode nil
              tab-width 2
              c-basic-offset 2))
(add-hook 'java-mode-hook #'patdel0-java-indentation-style-h)

(setq lsp-disabled-clients '(eslint boot-ls))

(after! lsp-ui
  (setq lsp-ui-doc-enable nil
        lsp-ui-doc-show-with-cursor nil
        lsp-ui-doc-show-with-mouse nil))

(add-hook! 'eshell-first-time-mode-hook
           (eshell/alias "jenv" "~/.jenv/bin/jenv $*"))

(setq vterm-shell "/usr/bin/zsh")

(global-visual-line-mode 1)

(setq-default fill-column 80)
(add-hook! 'prog-mode-hook #'display-fill-column-indicator-mode)

(setq doom-theme 'doom-ayu-dark)

(setq display-line-numbers-type 'relative)

(modify-frame-parameters nil '((undecorated . t) (skip-taskbar . t)))

(setq emacs-everywhere-frame-parameters
      '((width . 80)        ;; ~600px)
        (height . 15)       ;; 15 characters tall
        (undecorated . t)   ;; remove title bar
        (skip-taskbar . t)  ;; do not show in taskbar
        (vertical-scroll-bars . nil)
        (horizontal-scroll-bars . nil)))

(setq org-directory "~/org/")

(with-eval-after-load 'org
  (add-to-list 'org-agenda-files (expand-file-name "roam" org-directory) t)
  (add-to-list 'org-agenda-files (expand-file-name "roam/daily" org-directory) t))

;; Keymaps
(map! :leader (:prefix "t" :desc "[T]angle [O]rg file" "o" 'org-babel-tangle))

(setq org-drawers '("PROPERTIES" "LOGBOOK"))

(defun patdel0-org-refold-drawers-h()
  (save-excursion
    (goto-char (point-min))
    (while (re-search-forward "^:\\(PROPERTIES\\|LOGBOOK\\):" nil t)
      (org-flag-drawer t))))

(add-hook! 'org-cycle-hook 'patdel0-org-refold-drawers-h)

(use-package! anki-editor)

;; Keymaps
(map! :leader "n p" 'anki-editor-push-notes :desc "Push Anki notes" )

;; (eradio-play "https://somafm.com/bossa256.pls")

(map! :leader (:prefix ("r" . "eradio") :desc "Play a radio channel" "p" 'eradio-play))
(map! :leader (:prefix ("r" . "eradio") :desc "Stop the radio player" "s" 'eradio-stop))
(map! :leader (:prefix ("r" . "eradio") :desc "Toggle the radio player" "t" 'eradio-toggle))

(setq eradio-channels '(("def con - soma fm" . "https://somafm.com/defcon256.pls")         ;; electronica with defcon-speaker bumpers
                        ("metal - soma fm"   . "https://somafm.com/metal130.pls")          ;; \m/
                        ("bossa beyond - soma fm"  . "https://somafm.com/bossa256.pls")    ;; bossa nova
                        ("ambient - soma fm"  . "https://somafm.com/groovesalad256.pls")   ;; ambient and chill
                        ("swiss classic - classical" . "https://stream.srg-ssr.ch/srgssr/rsc_de/mp3/128") ;; ad-free classical (128k MP3)
                        ("venice classic - classical" . "https://uk2.streamingpulse.com/ssl/vcr2")        ;; baroque, classical & romantic
                        ("new classics - klassik radio" . "http://stream.klassikradio.de/newclassics/mp3-192") ;; modern classical & neoclassical (192k MP3)
                        ("piano solo - klassik radio" . "http://stream.klassikradio.de/piano/mp3-192")         ;; contemporary & classical solo piano (192k MP3)
                        ("neoclassical - radio caprice" . "http://79.120.39.202:8002/neoclassical")            ;; 20th/21st century neoclassical
                        ))

(defun patdel0--zizzu-project-root (directory)
  "Use the Zizzu Store Git root for DIRECTORY, including its frontend."
  (let ((root (expand-file-name "~/code/github.com/zizzu-store/")))
    (when (and (file-in-directory-p directory root)
               (file-exists-p (expand-file-name ".git" root)))
      root)))

(after! projectile
  (add-to-list 'projectile-project-root-functions #'patdel0--zizzu-project-root)
  (clrhash projectile-project-root-cache))

(defun patdel0/run-project-script (with-args)
  "Run a project script, prompting for arguments when WITH-ARGS is non-nil."
  (interactive "P")
  (let* ((default-directory (projectile-project-root))
         (scripts (and default-directory
                       (file-directory-p "script")
                       (seq-filter (lambda (name)
                                     (let ((file (expand-file-name name "script")))
                                       (and (file-regular-p file)
                                            (file-executable-p file))))
                                   (directory-files "script" nil
                                                    directory-files-no-dot-files-regexp)))))
    (unless scripts (user-error "No executable files in the project's script/ directory"))
    (let* ((script (completing-read "Project script: " scripts nil t))
           (args (when with-args
                   (split-string-and-unquote (read-string "Script arguments: ")))))
      (compile (mapconcat #'shell-quote-argument
                          (cons (concat "./script/" script) args) " ")))))

(map! :leader :desc "Run project script" "p S" #'patdel0/run-project-script)

(map! :leader "s w" 'eww :desc "Search the web")
(setq eww-auto-rename-buffer 'title)
(setq eww-buffers-queryable nil)

(map! :leader "s d" 'devdocs-lookup :desc "Search offline docs")

(defun patdel0/execute-command-by-description (prefix)
  "Search command descriptions and run the selected command with PREFIX."
  (interactive "P")
  (let ((candidates nil))
    (dolist (command (apropos-internal "" #'commandp))
      (when-let* ((doc (ignore-errors (documentation command t)))
                  (summary (car (split-string doc "\n" t "[ \t]+"))))
        (push (cons (format "%s  [%s]" summary command)
                    (symbol-name command))
              candidates)))
    (when-let* ((choice (completing-read "Command description: " candidates nil t))
                (name (cdr (assoc choice candidates))))
      (execute-extended-command prefix name))))

(map! :leader
      :desc "Search command descriptions" "s c" #'patdel0/execute-command-by-description)

(use-package! gptel)
(setq gptel-default-mode 'org-mode)
(setq
 gptel-model 'gemini-3.5-flash-lite
 gptel-backend (gptel-make-gemini "Gemini"
                 :models '(gemini-3.5-flash-lite)
                 ;; A function is resolved per request, so the key is read
                 ;; after .env is loaded and picks up later edits to it.
                 :key (lambda () (getenv "GPTEL_API_KEY"))
                 :stream t))

(gptel-make-preset 'create-and-rate-questions
  :description "Create and Rate an Org Anki note for interview relevance"
  :rewrite-directive
  (concat "Process each existing Org heading that contains a question as a separate Anki note.\n"
          "Copy every heading line verbatim, including its exact number of leading asterisks. "
          "Keep heading order and nesting, and copy all existing text, indentation, blank lines and source blocks verbatim. "
          "Do not create headings, reindent the selection or answer any questions.\n"
          "Score how useful studying this topic would be for a typical technical interview in the relevant language or role. "
          "Consider whether the knowledge transfers to common interview problems, even when this exact question is rarely asked. "
          "Use this scale: 90–100 for core skills used across many interviews (loops, collections, complexity); "
          "70–80 for common concepts or practical tasks (Java equals/hashCode, testing boundaries); "
          "40–60 for useful but less common details (numeric promotion rules); "
          "20–30 for specialised knowledge with limited transfer (framework-specific settings); "
          "0–10 for trivia or topics with almost no practical interview value. "
          "Choose the best-fitting score in steps of 10 and put one tag, such as interview-70, in ANKI_TAGS. "
          "Replace any previous interview score tag and preserve all other tags.\n"
          "For each question, add missing ANKI_NOTE_TYPE (Basic), ANKI_DECK (Default) and ANKI_TAGS properties. "
          "Keep existing note types, decks and unrelated properties. Use the existing property drawer and match its indentation. "
          "If a drawer is missing, insert one below the heading and any planning line, matching nearby drawers when present.\n"
          "Return the complete selection as raw Org text, without commentary or Markdown fences."))

(setq elcord-editor-icon "emacs_material_icon")
(elcord-mode 1)
