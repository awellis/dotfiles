(setq user-full-name "Andrew Ellis"
      user-mail-address "andrewellis@pm.me")

;; Available themes are listed in ~/.config/doom/themes
;; Set default colors to prevent white flash during catppuccin loading.
;; Merge (don't `setq' the whole list): a wholesale replace wipes Doom's own
;; default-frame-alist entries, notably (vertical-scroll-bars) which disables
;; the scroll bars, plus menu-bar-lines/tool-bar-lines.
(dolist (pair '((background-color . "#1e1e2e")
                (foreground-color . "#cdd6f4")))
  (add-to-list 'default-frame-alist pair))
(setq initial-frame-alist (copy-alist default-frame-alist))

(setq doom-theme 'catppuccin)
(use-package! catppuccin-theme :init (setq catppuccin-flavor 'mocha))

;; Doom exposes five (optional) variables for controlling fonts:
;; - `doom-font'
;; - `doom-variable-pitch-font'
;; - `doom-big-font' -- used for `doom-big-font-mode'
;; - `doom-unicode-font' -- for unicode glyphs
;; - `doom-serif-font' -- for serif fonts

;; Configure Fira Code with larger size
;; Use different font names based on OS (macOS has "Fira Code", Linux has "FiraCode Nerd Font Mono")
(setq doom-font (font-spec :family (if (eq system-type 'darwin) "Fira Code" "FiraCode Nerd Font Mono") :size 16)
      doom-variable-pitch-font (font-spec :family "FiraCode Nerd Font" :size 16)
      doom-big-font (font-spec :family (if (eq system-type 'darwin) "Fira Code" "FiraCode Nerd Font Mono") :size 20))

;; Doom's :ui ligatures (+extras +fira) already enables global-ligature-mode
;; with the standard programming ligatures. ligature.el unions the `t' set
;; with each mode's set, so we only add the R/Julia operators here.
(after! ligature
  (ligature-set-ligatures
   't
   '("%>%" "%<%" "%$%" "%T>%" "%<>%" "%in%" "%nin%"
     ".<" ".>" ".+" ".-" ".*" "./" ".^" ".%" ".<=" ".>=" ".==" ".!=")))

;; Prevent polymode from transferring problematic modes between buffers
;; This eliminates ligature loss and font-lock conflicts during mode switches
(after! polymode
  ;; Remove problematic modes from the list of modes that polymode manages
  (setq polymode-move-these-minor-modes-from-old-buffer
        (delq 'ligature-mode polymode-move-these-minor-modes-from-old-buffer))
  (setq polymode-move-these-minor-modes-from-base-buffer
        (delq 'ligature-mode polymode-move-these-minor-modes-from-base-buffer))

  ;; Also prevent font-lock conflicts - each mode should handle its own syntax highlighting
  (setq polymode-move-these-minor-modes-from-old-buffer
        (delq 'font-lock-mode polymode-move-these-minor-modes-from-old-buffer))
  (setq polymode-move-these-minor-modes-from-base-buffer
        (delq 'font-lock-mode polymode-move-these-minor-modes-from-base-buffer))

  ;; Ensure proper syntax highlighting refresh after polymode operations
  (add-hook 'polymode-init-inner-hook #'font-lock-ensure)
  (add-hook 'polymode-init-host-hook #'font-lock-ensure))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; Configure smartparens to highlight matching parentheses
(after! smartparens
  ;; Enable pair highlighting
  (setq sp-show-pair-from-inside t)  ; Highlight when cursor is inside
  (setq sp-show-pair-delay 0)        ; Show matches instantly

  ;; Make sure it's enabled globally
  (show-smartparens-global-mode 1))

;; Map macOS Command key for cut/copy/paste (macOS only)
(when (featurep :system 'macos)
  (map! "s-c" #'kill-ring-save     ;; ⌘C
        "s-x" #'kill-region        ;; ⌘X
        "s-v" #'yank))             ;; ⌘V

(after! evil
  (map! :i "C-x C-s" #'save-buffer
        :i "C-x C-y" #'yasnippet-capf))

(defconst my/prose-preview-stylesheet
  (concat "file://" (expand-file-name "~/.config/preview/prose.css"))
  "Shared stylesheet for Markdown and Org browser previews.")

;; Auto-generate/update a Table of Contents inside Org buffers
(use-package! org-make-toc
  :hook (org-mode . org-make-toc-mode))

(setq org-directory
      (if (eq system-type 'darwin)
          "~/Library/Mobile Documents/com~apple~CloudDocs/Org/"
        "~/Syncthing/org/"))

(after! ox-html
  (setq org-html-head-include-default-style nil
        org-html-head
        (format
         "<link rel='stylesheet' type='text/css' href='%s' />\n<script>document.addEventListener('DOMContentLoaded', () => document.body.classList.add('markdown-body'));</script>"
         my/prose-preview-stylesheet)))

(use-package! org-fragtog
  :hook (org-mode . org-fragtog-mode))

;; General org-babel session management
(after! org
  ;; Keep sessions alive and don't kill them immediately
  (setq org-babel-session-async-timeout 60)
  
  ;; Better process management for org-babel sessions
  (setq org-babel-default-header-args
        '((:session . "none")
          (:results . "replace")
          (:exports . "code")
          (:cache . "no")
          (:noweb . "no")
          (:hlines . "no")
          (:tangle . "no")
          (:eval . "never-export")))
  
  ;; Don't kill sessions on errors
  (setq org-babel-error-buffer-name "*Org-Babel Error Output*")

  ;; Keep inferior processes alive
  (setq org-babel-persistent-session t)

  ;; --- Readability: blank line before every new heading so captures/refiles
  ;; don't pile into one wall of text.
  (setq org-blank-before-new-entry '((heading . t) (plain-list-item . auto)))
  (setq org-cycle-separator-lines 2)

  ;; TODO keywords. NOTE: your iOS tool writes `☛ TODO' / `✓ DONE' into
  ;; inbox.org; those symbols break keyword parsing. Fix that tool to emit
  ;; plain TODO/DONE, and clean existing entries (see cleanup command).
  (setq org-todo-keywords
        '((sequence "TODO(t)" "INPROGRESS(i)" "WAITING(w)" "|" "DONE(d)" "CANCELLED(c)")))

  (setq org-todo-keyword-faces
        '(("INPROGRESS" . (:foreground "#f9e2af" :weight bold))
          ("WAITING"    . (:foreground "#a6adc8" :weight bold))
          ("CANCELLED"  . (:foreground "#6c7086" :weight bold :strike-through t))))

  ;; Tag taxonomy
  (setq org-tag-alist
        '((:startgroup)
          ("@home" . ?h) ("@work" . ?w) ("@out" . ?o) ("@phone" . ?p)
          (:endgroup)
          ("errand" . ?e) ("meeting" . ?m) ("read" . ?r)
          ("statistics" . ?s) ("note" . ?n)
          ("thisweek" . ?W) ("thismonth" . ?M)))

  ;; Org refile targets configuration - dynamically find all .org files
  (setq org-refile-targets
        `(,@(mapcar (lambda (file) (list file :maxlevel 2))
                    (directory-files-recursively
                     (expand-file-name "areas/" org-directory) "\\.org$"))
          ,@(mapcar (lambda (file) (list file :maxlevel 2))
                    (directory-files-recursively
                     (expand-file-name "projects/" org-directory) "\\.org$"))
          (,(expand-file-name "inbox.org" org-directory) :maxlevel . 2)
          (nil :maxlevel . 9)))
  
  ;; Refile interface configuration
  (setq org-refile-use-outline-path 'file)     ; Show file name in path
  (setq org-outline-path-complete-in-steps nil) ; Single-step completion
  (setq org-refile-allow-creating-parent-nodes 'confirm) ; Create new headings
  
  ;; Custom agenda commands
  (setq org-agenda-custom-commands
        '(("d" "Daily Agenda"
           ((agenda "" ((org-agenda-span 'day)
                        (org-deadline-warning-days 7)))
            (tags-todo "+PRIORITY=\"A\""
                       ((org-agenda-overriding-header "High Priority Tasks")))))
          ("w" "This Week"
           ((agenda "" ((org-agenda-span 'week)
                        (org-agenda-start-on-weekday 1))) ; Start on Monday
            (tags-todo "+thisweek|+weekly"
                       ((org-agenda-overriding-header "Do This Week")))
            (tags-todo "DEADLINE>=\"<today>\"+DEADLINE<=\"<+1w>\""
                       ((org-agenda-overriding-header "Due This Week")))))
          ("m" "This Month"
           ((agenda "" ((org-agenda-span 'month)))
            (tags-todo "+thismonth|+monthly"
                       ((org-agenda-overriding-header "Do This Month")))
            (tags-todo "DEADLINE>=\"<today>\"+DEADLINE<=\"<+1m>\""
                       ((org-agenda-overriding-header "Due This Month")))))
          ("s" "Stuck/Stale"
           ((tags-todo "TODO=\"TODO\""
                       ((org-agenda-overriding-header "Unscheduled TODOs")
                        (org-agenda-skip-function
                         '(org-agenda-skip-entry-if 'scheduled 'deadline))))
            (tags-todo "DEADLINE<=\"<today>\""
                       ((org-agenda-overriding-header "Overdue")))))))

  ;; Configure deadline warning days for different time windows
  (setq org-deadline-warning-days 7)  ; Start warning 7 days before deadline
  
  ;; Custom faces for deadline warnings
  (setq org-agenda-deadline-faces
        '((1.0 . org-warning)              ; Due today or overdue
          (0.5 . org-upcoming-deadline)    ; Due within half the warning period
          (0.0 . org-upcoming-distant-deadline))) ; Due later
  
  ;; Ensure agenda starts on current day
  (setq org-agenda-start-day nil)  ; nil means today
  (setq org-agenda-start-on-weekday 1)  ; Start on Monday (1), set to nil to start on today
  (setq org-agenda-span 'day)  ; Default to day view
  
  ;; Set Monday as first day of the week (instead of Sunday)
  (setq calendar-week-start-day 1)  ; 0 = Sunday, 1 = Monday

  ;; Set org-agenda-files to automatically include all .org files in projects/ and areas/
  (setq org-agenda-files
        (append
         ;; Core files
         (mapcar (lambda (file)
                   (expand-file-name file org-directory))
                 '("inbox.org"
                   "inbox-mobile.org"
                   "reminders-beorg.org"
                   "beorg-customize-init.org"))
         ;; All .org files in specified directories
         (mapcan (lambda (dir)
                   (directory-files (expand-file-name dir org-directory) t "\\.org$"))
                 '("areas/" "projects/")))))

;; Doom's normal-state `]' is a prefix; keep agenda day navigation in both states.
(after! evil-org-agenda
  (evil-define-key* '(normal motion) evil-org-agenda-mode-map
    (kbd "]") #'org-agenda-later
    (kbd "[") #'org-agenda-earlier))

(after! org
  (let ((org (lambda (f) (expand-file-name f org-directory))))
    (setq org-capture-templates
          `(;; --- Frictionless inbox: dump now, refile during review ---
            ("t" "Task → inbox" entry (file ,(funcall org "inbox.org"))
             "* TODO %?\n%U" :prepend t :empty-lines 1)
            ("n" "Note → inbox" entry (file ,(funcall org "inbox.org"))
             "* %? :note:\n%U" :prepend t :empty-lines 1)

            ;; --- Direct-to-file: when you already know where it belongs ---
            ("w" "Work task" entry
             (file+headline ,(funcall org "areas/work.org") "Tasks")
             "* TODO %?\n%U" :prepend t :empty-lines 1)
            ("P" "Personal task" entry
             (file+headline ,(funcall org "areas/personal.org") "Tasks")
             "* TODO %?\n%U" :prepend t :empty-lines 1)
            ("s" "Shopping item" entry
             (file+headline ,(funcall org "inbox.org") "Shopping")
             "* TODO %?" :prepend t :empty-lines 1)

            ;; --- Structured ---
            ("m" "Meeting" entry
             (file+headline ,(funcall org "inbox.org") "Meetings")
             "* Meeting: %^{Title} :meeting:\n%U\n** Notes\n- %?\n** Actions\n- [ ] "
             :empty-lines 1)
            ("d" "Daily review" entry
             (file+olp+datetree ,(funcall org "journal/%Y.org"))
             "* Daily Review\n** Top 3\n1. %?\n2. \n3. \n" :tree-type week)
            ("p" "New project" plain
             (file (lambda () (read-file-name "Project file: "
                                              ,(funcall org "projects/"))))
             "#+title: %^{Project Name}\n\n* Tasks\n** TODO %?\n\n* Notes\n"
             :unnarrowed t :kill-buffer t)))))

(defun my/archive-all-done-items ()
  "Archive all DONE items in all agenda files."
  (interactive)
  (org-map-entries 'org-archive-subtree "/DONE" 'agenda))

;; Lives under the org-agenda prefix (SPC o a A) rather than SPC o A, which is
;; Doom's own `org-agenda' dispatcher. Note SPC m A is already
;; `org-archive-subtree-default', so it isn't free either.
;; NOTE: `:prefix-map', not `:prefix'. Under Doom v2's `map!' compat shim a bare
;; (:prefix ("o" . "open")) rebinds SPC o to a *fresh* keymap, orphaning
;; `doom-leader-open-map' and silently discarding every binding made before it.
(map! :leader
      (:prefix-map ("o" . "open")
       ;; Bare "a" with NO description string: supplying one would rebuild the
       ;; sub-keymap and drop Doom's own a/t/m/v agenda entries.
       (:prefix "a"
        :desc "Archive all DONE items" "A" #'my/archive-all-done-items)))

(after! org
  ;; "i" in the agenda dispatcher (SPC o A, SPC o a a, or C-c a) shows the inbox.
  (add-to-list 'org-agenda-custom-commands
               '("i" "Inbox — process & refile"
                 ((tags "inbox"
                        ((org-agenda-overriding-header
                          "📥 Inbox — refile with C-c C-w, rebuild with g")))))
               t))

(map! :leader
      (:prefix-map ("o" . "open")
       :desc "Open inbox" "i"
       (cmd! (find-file (expand-file-name "inbox.org" org-directory)))))

;; Portable R executable
(defvar +r-executable (or (executable-find "R") "/usr/local/bin/R")
  "Path to the R executable used by ESS and Org Babel.")

(after! org
  ;; Set R command for org-babel
  (setq org-babel-R-command (format "%s --slave --no-save" +r-executable))

  ;; Don't ask for confirmation when executing R code blocks
  (setq org-confirm-babel-evaluate nil)

  ;; Default header arguments for R blocks
  (setq org-babel-default-header-args:R
        '((:results . "output")
          (:session . "*R*")
          (:eval . "never-export"))))

;; Portable Python executable
(defvar python-executable (or (executable-find "python3") "python3")
  "Path to the Python executable used by Org Babel.")

;; Set up Python support for org-mode
;; Since we have (org +python) in init.el, Doom should handle ob-python loading
(after! org
  ;; Set the Python command for org-babel
  (setq org-babel-python-command python-executable)
  
  ;; Set default header arguments for Python
  (setq org-babel-default-header-args:python
        '((:results . "output")
          (:session . "*Python*"))))

;; Portable Julia executable
(defvar julia-executable (or (executable-find "julia") "julia")
  "Path to the Julia executable used by Org Babel.")

;; Set up Julia support for org-mode
(after! org
  (require 'ob-julia nil t)
  
  ;; Add Julia to org-babel languages
  (add-to-list 'org-babel-load-languages '(julia . t))
  (org-babel-do-load-languages 'org-babel-load-languages org-babel-load-languages)
  
  ;; Set the Julia command for org-babel with interactive flags
  (setq org-babel-julia-command (concat julia-executable " --interactive"))
  
  ;; Julia session management
  (setq org-babel-julia-startup-with-prompt t)
  
  ;; Set default header arguments for Julia
  (setq org-babel-default-header-args:julia
        '((:results . "output")
          (:session . "*Julia*")
          (:exports . "both")
          (:eval . "never-export"))))

(use-package! lean4-mode
  :commands lean4-mode
  :init
  ;; Override lean4-mode's synchronous default before the package is loaded.
  ;; Otherwise project-root prompts can block macOS GUI startup in *Minibuf-1*.
  (setq lean4-mode-hook '(lsp-deferred)))

(after! org
  ;; An Emacs session started before `doom sync' may not see the package yet.
  (when (require 'ob-agent-shell nil t)
    (add-to-list 'org-babel-load-languages '(agent-shell . t))
    (add-to-list 'org-src-lang-modes '("agent-shell" . text))
    (setf (alist-get :eval org-babel-default-header-args:agent-shell) "never-export")
    ;; Keep confirmation off for existing languages, but ask before sending prompts.
    (setq org-confirm-babel-evaluate
          (lambda (lang _body) (equal lang "agent-shell")))))

;; macOS-specific app integration
(when (featurep :system 'macos)
  ;; Add message: link type for macOS Messages.app
  ;; This allows links like [[message:ABC123]] to open in Messages
  (require 'org)
  (org-add-link-type "message"
   (lambda (id)
    (shell-command
     (concat "open message:" id))))

  ;; Enable org-mac-link for macOS app integration
  ;; This package is included with Doom Emacs in the (org +mac) module
  (use-package! org-mac-link
    :after org
    :config
    ;; Load the package first
    (require 'org-mac-link)

    ;; Keybindings using Doom's map! macro
    ;; Local leader bindings (SPC m prefix in normal mode)
    (map! :map org-mode-map
          :localleader
          "g l" #'org-mac-link-get-link  ; Grab link from last active app
          "g g" #'org-mac-grab-link)      ; Interactive menu to choose app

    ;; Alternative C-c prefix bindings for insert mode or non-evil users
    (map! :map org-mode-map
          "C-c l l" #'org-mac-link-get-link  ; Grab link from last active app
          "C-c l g" #'org-mac-grab-link)))   ; Interactive menu to choose app

;; Note: The grabbed links will be formatted as org links automatically:
;; - Mail: [[message://message-id][Subject of Email]]
;; - Safari: [[https://example.com][Page Title]]
;; - Finder: [[file:/path/to/file.txt][file.txt]]

(use-package! org-draw
  :commands (org-draw org-draw-edit org-draw-setup org-draw-menu)
  :init
  ;; Figures resolve relative to the visited org file, so a drawing travels with
  ;; the document rather than living in a central attachment store.
  (setq org-draw-directory "figures"
        ;; Doom leaves `org-image-actual-width' nil, so the `#+ATTR_ORG: :width'
        ;; line org-draw writes is honoured. Cap inline figures at a readable
        ;; width instead of the canvas' native pixel size.
        org-draw-insert-attr-width 600
        ;; Require a 6-digit code before a browser can push into a buffer. Paired
        ;; tokens persist, so this costs one `org-draw-setup' per device and makes
        ;; the server safe to run on a shared network (BFH, conference wifi).
        ;; Set to nil for a trusted LAN only.
        org-draw-require-pairing t))

;; Bindings live outside `:config': org-draw only loads when one of its commands
;; runs, and these keys are what run them.
(after! org
  (map! :map org-mode-map
        :localleader
        "D" #'org-draw-menu)

  (map! :map org-mode-map
        "C-c d d" #'org-draw
        "C-c d e" #'org-draw-edit
        "C-c d s" #'org-draw-setup))

;; Disable the "Really exit Emacs?" confirmation
(setq confirm-kill-emacs nil)

;; Enable auto-save for all buffers
(setq auto-save-default t)

;; Auto-save every 300 characters typed
(setq auto-save-interval 300)

;; Auto-save after 30 seconds of idle time
(setq auto-save-timeout 30)

;; Function to save without prompting
(defun save-some-buffers-without-asking ()
  "Save all file-visiting buffers without asking."
  (save-some-buffers t))

;; Save buffers when Emacs loses focus (when you switch to another app)
(add-hook 'focus-out-hook 'save-some-buffers-without-asking)

;; Auto-save after idle time using a timer
(run-with-idle-timer 30 t (lambda () (save-some-buffers-without-asking)))

(after! markdown-mode
  ;; Doom's Pandoc command still uses option names deprecated in Pandoc 3.11.
  ;; Use advice rather than redefining the function so Doom's autoload cannot
  ;; overwrite this fix later in the startup sequence.
  (defadvice! my/markdown-compile-pandoc-a (beg end output-buffer)
    :override #'+markdown-compile-pandoc
    "Compile Markdown with Pandoc using its current option names."
    (when (executable-find "pandoc")
      (call-process-region beg end "pandoc" nil output-buffer nil
                           "-f" "markdown+smart+autolink_bare_uris+emoji+tex_math_single_backslash+tex_math_double_backslash"
                           "-t" "html"
                           "--math-method=mathml"
                           "--syntax-highlighting=pygments")))

  (setq markdown-enable-math t
        markdown-css-paths (list my/prose-preview-stylesheet)
        markdown-xhtml-header-content
        (concat "<meta name='viewport' content='width=device-width, initial-scale=1, shrink-to-fit=no'>"
                "<script>document.addEventListener('DOMContentLoaded', () => document.body.classList.add('markdown-body'));</script>")))

(defun my/prose-preview ()
  "Save and open the current Markdown file in the shared prose preview."
  (interactive)
  (let ((file (buffer-file-name (buffer-base-buffer))))
    (if (or (null file)
            (string-match-p "\\.\\(qmd\\|[rR]md\\)\\'" file)
            (not (executable-find "prose-preview")))
        (call-interactively #'markdown-preview)
      (save-buffer)
      (call-process "prose-preview" nil 0 nil file))))

;; With (markdown +tree-sitter), .md files open in markdown-ts-mode, which Doom
;; gives its own keymap, so the binding has to go in both maps.
(map! :after markdown-mode
      :map markdown-mode-map
      :localleader
      "p" #'my/prose-preview)
(map! :after markdown-ts-mode
      :map markdown-ts-mode-map
      :localleader
      "p" #'my/prose-preview)

(after! tex
  (setq-default TeX-engine 'luatex
                TeX-PDF-mode t))

(defconst my/julia-language-server-project
  (expand-file-name "~/.julia/environments/emacs-languageserver")
  "Isolated Julia environment containing LanguageServer.jl.")

(after! eglot-jl
  ;; eglot-jl's bundled LanguageServer project uses an older server API that is
  ;; incompatible with the installed Julia release. Prefer the maintained
  ;; LanguageServer `runserver' entry point from our tooling environment.
  (set-eglot-client!
   '(julia-mode julia-ts-mode ess-julia-mode)
   (list "julia"
         "--startup-file=no"
         (concat "--project=" my/julia-language-server-project)
         "-e" "using LanguageServer; runserver()")))

(after! julia-repl
  (setq julia-repl-switches "--project=@."))

(after! ess
  ;; Core ESS settings following 2024-2025 best practices
  (setq inferior-R-program-name +r-executable
        ;; Working directory: Use lambda function that returns current file's directory
        ess-startup-directory-function (lambda () default-directory)
        ;; Don't prompt for directory
        ess-ask-for-ess-directory nil
        ;; Style and behavior - Use RStudio style for better indentation
        ess-style 'RStudio
        ess-eval-visibly-p 'nowait
        ess-nuke-trailing-whitespace-p t))

;;
;;; RMarkdown Support (poly-R)

(use-package! poly-R
  :after polymode
  :config
  ;; Associate .Rmd files with poly-markdown+r-mode
  (add-to-list 'auto-mode-alist '("\\.[rR]md\\'" . poly-markdown+r-mode)))

;;
;;; Quarto Support (tree-sitter default, Polymode fallback)

(require 'cl-lib)
(require 'subr-x)
(require 'url-util)

(defun my/quarto--ignored-path-p (path)
  "Return non-nil when PATH is inside a generated or project-internal directory."
  (string-match-p
   "/\\(?:\\.git\\|\\.quarto\\|docs\\|_site\\|renv\\)/"
   path))

(defun my/quarto--project-documents (root)
  "Return source Quarto documents below ROOT."
  (cl-remove-if
   #'my/quarto--ignored-path-p
   (directory-files-recursively root "\\.qmd\\'")))

(defun my/quarto--included-files (document)
  "Return existing files included by Quarto DOCUMENT."
  (with-temp-buffer
    (insert-file-contents document)
    (goto-char (point-min))
    (let (included)
      (while
          (re-search-forward
           "{{<[[:space:]]*include[[:space:]]+\\(?:\"\\([^\"]+\\)\"\\|'\\([^']+\\)'\\|\\([^[:space:]>]+\\)\\)[[:space:]]*>}}"
           nil t)
        (let* ((path (or (match-string 1)
                         (match-string 2)
                         (match-string 3)))
               (resolved (expand-file-name path (file-name-directory document))))
          (when (file-exists-p resolved)
            (push (file-truename resolved) included))))
      included)))

(defun my/quarto--reverse-include-graph (root)
  "Map each included file below ROOT to the Quarto documents that include it."
  (let ((reverse (make-hash-table :test #'equal)))
    (dolist (document (my/quarto--project-documents root))
      (let ((parent (file-truename document)))
        (dolist (included (my/quarto--included-files parent))
          (puthash included
                   (cons parent (gethash included reverse))
                   reverse))))
    reverse))

(defun my/quarto--dependent-documents (file reverse-graph)
  "Return every Quarto document that transitively includes FILE."
  (let ((visited (make-hash-table :test #'equal))
        dependents)
    (cl-labels
        ((visit (node)
           (dolist (parent (delete-dups (gethash node reverse-graph)))
             (unless (gethash parent visited)
               (puthash parent t visited)
               (push parent dependents)
               (visit parent)))))
      (visit file))
    (sort (delete-dups dependents) #'string<)))

(defun my/quarto--render-targets (file reverse-graph)
  "Return terminal Quarto documents that transitively include FILE."
  (let ((dependents (my/quarto--dependent-documents file reverse-graph)))
    (or
     (cl-remove-if
      (lambda (document)
        (gethash document reverse-graph))
      dependents)
     (list file))))

(defconst my/quarto--preview-render-command
  "90B3C9E8-0DBC-4BC0-B164-AA2D5C031B28"
  "Quarto preview endpoint used to render a file and reload browser clients.")

(defun my/quarto--live-preview-url ()
  "Return the current project's live Quarto preview URL, when available."
  (when (require 'quarto-ts-preview nil t)
    (when-let* ((session (quarto-ts-preview--session))
                (process (quarto-ts-preview-session-process session))
                ((process-live-p process)))
      (quarto-ts-preview-session-url session))))

(defun my/quarto--preview-render-url (preview-url target root)
  "Return the live-preview render URL for TARGET below ROOT."
  (let ((path
         (mapconcat #'url-hexify-string
                    (split-string (file-relative-name target root) "/" t)
                    "/")))
    (format "%s/%s/%s"
            (string-remove-suffix "/" preview-url)
            my/quarto--preview-render-command
            path)))

(defun my/quarto-render-current-and-dependents ()
  "Render the current file's Quarto dependents and refresh the live preview."
  (interactive)
  (unless buffer-file-name
    (user-error "The current buffer is not visiting a file"))
  (let* ((root (or (locate-dominating-file buffer-file-name "_quarto.yml")
                   (user-error "Not in a Quarto project")))
         (root (file-truename root))
         (current (file-truename buffer-file-name))
         (default-directory root))
    (save-some-buffers
     t (lambda ()
         (and buffer-file-name
              (file-in-directory-p buffer-file-name root))))
    (let* ((reverse-graph (my/quarto--reverse-include-graph root))
           (dependents (my/quarto--dependent-documents current reverse-graph))
           (targets (my/quarto--render-targets current reverse-graph)))
      (when (and (equal targets (list current))
                 (not (string-equal (file-name-extension current) "qmd")))
        (user-error "No Quarto document includes the current file"))
      (let* ((preview-url (my/quarto--live-preview-url))
             (render-command
              (mapconcat
               (lambda (target)
                 (format "quarto render %s"
                         (shell-quote-argument
                          (file-relative-name target root))))
               targets
               " && "))
             (invalidate-command
              (when (and preview-url dependents)
                (concat
                 "touch "
                 (mapconcat
                  (lambda (document)
                    (shell-quote-argument
                     (file-relative-name document root)))
                  dependents
                  " "))))
             (reload-command
              (when preview-url
                (let* ((requests
                        (mapcar
                         (lambda (target)
                           (format "curl --fail --silent --show-error %s"
                                   (shell-quote-argument
                                    (my/quarto--preview-render-url
                                     preview-url target root))))
                         targets))
                       (final-reload (car requests)))
                  (string-join
                   (append requests
                           (list "sleep 1" final-reload))
                   " && "))))
             (command
              (string-join
               (delq nil (list render-command invalidate-command reload-command))
               " && ")))
        (message "Rendering %s%s"
                 (mapconcat (lambda (target)
                              (file-relative-name target root))
                            targets ", ")
                 (if reload-command "; refreshing live preview" ""))
        (compilation-start command 'compilation-mode
                           (lambda (_) "*quarto render*"))))))

(map! :leader
      (:prefix-map ("o" . "open")
       :desc "Render Quarto dependents" "q"
       #'my/quarto-render-current-and-dependents))

(defun my/quarto-use-polymode ()
  "Reopen the current Quarto document with the Polymode fallback."
  (interactive)
  (require 'quarto-mode)
  (poly-quarto-mode))

(use-package! quarto-ts-mode
  :commands (quarto-ts-panache-ensure
             quarto-ts-panache-format-buffer
             quarto-ts-panache-code-actions
             quarto-ts-panache-reconnect)
  :mode (("\\.qmd\\'" . quarto-ts-mode)
         ("_quarto\\.ya?ml\\'" . quarto-ts-project-mode))
  :init
  (setq quarto-ts-panache-auto-start nil
        quarto-ts-hide-markup nil
        quarto-ts-preview-arguments '("--no-browser" "--no-navigate" "--no-watch-inputs"))
  :config
  (map! :map quarto-ts-mode-map
        :n "]r" #'quarto-ts-cell-next
        :n "[r" #'quarto-ts-cell-previous
        :n "M-n" #'quarto-ts-cell-next
        :n "M-p" #'quarto-ts-cell-previous
        :i "M-n" #'quarto-ts-cell-next
        :i "M-p" #'quarto-ts-cell-previous
        :localleader
        :desc "Quarto option help" "h" #'quarto-ts-yaml-describe-option
        :desc "Use Polymode fallback" "M" #'my/quarto-use-polymode
        (:prefix ("c" . "cells")
         :desc "Next cell" "n" #'quarto-ts-cell-next
         :desc "Previous cell" "p" #'quarto-ts-cell-previous
         :desc "Mark cell" "m" #'quarto-ts-cell-mark
         :desc "Toggle cell fold" "f" #'quarto-ts-cell-toggle-fold
         :desc "Fold all cells" "F" #'quarto-ts-cell-fold-all
         :desc "Unfold all cells" "u" #'quarto-ts-cell-unfold-all)
        (:prefix ("d" . "document")
         :desc "Start Panache" "e" #'quarto-ts-panache-ensure
         :desc "Format document" "f" #'quarto-ts-panache-format-buffer
         :desc "Code actions" "a" #'quarto-ts-panache-code-actions
         :desc "Reconnect Panache" "r" #'quarto-ts-panache-reconnect)
        (:prefix ("e" . "execute")
         :desc "Run cell" "e" #'quarto-ts-runner-run-cell
         :desc "Run cell and next" "n" #'quarto-ts-runner-run-cell-and-next
         :desc "Run line" "l" #'quarto-ts-runner-run-line
         :desc "Run region" "r" #'quarto-ts-runner-run-region
         :desc "Run cells above" "a" #'quarto-ts-runner-run-cells-above
         :desc "Run all cells" "b" #'quarto-ts-runner-run-all-cells
         :desc "Open REPL" "z" #'quarto-ts-runner-open-repl)
        (:prefix ("l" . "language")
         :desc "Open shadow buffer" "s" #'quarto-ts-shadow-open
         :desc "Start Eglot" "e" #'quarto-ts-eglot-ensure
         :desc "Rename symbol" "r" #'quarto-ts-eglot-rename
         :desc "Format cell" "f" #'quarto-ts-eglot-format-cell
         :desc "Code actions" "a" #'quarto-ts-eglot-code-actions)
        (:prefix ("i" . "insert")
         :desc "Citation" "c" #'quarto-ts-insert-citation
         :desc "Callout" "a" #'quarto-ts-insert-callout
         :desc "Shortcode" "s" #'quarto-ts-insert-shortcode)
        (:prefix ("p" . "preview")
         :desc "Start preview" "p" #'quarto-ts-preview-start
         :desc "Stop preview" "s" #'quarto-ts-preview-stop
         :desc "Browse preview" "b" #'quarto-ts-preview-browse
         :desc "Refresh preview" "r" #'quarto-ts-preview-refresh
         :desc "Preview log" "l" #'quarto-ts-preview-show-log
         :desc "Render document" "x" #'quarto-ts-render
         :desc "Render to format" "f" #'quarto-ts-render-to
         :desc "Render project" "P" #'quarto-ts-render-project))
  (map! :map quarto-ts-project-mode-map
        :localleader
        :desc "Quarto option help" "h" #'quarto-ts-yaml-describe-option
        :desc "Start YAML Eglot" "e" #'quarto-ts-yaml-eglot-ensure))

(use-package! quarto-mode
  :after polymode
  :config
  ;; Observable JS fences use `ojs', but polymode otherwise looks for a
  ;; nonexistent `ojs-mode'.  Treat them as JavaScript chunks instead.
  (add-to-list 'polymode-mode-name-aliases '(ojs . js-mode))

  ;; quarto-emacs sets these variables globally from its mode hook, causing
  ;; ordinary Markdown buffers to call the Quarto preview code.  Localize the
  ;; compiler choice in Polymode's base buffer and Markdown indirect buffers,
  ;; then restore Doom's compiler as the global default.
  (setq-default markdown-command #'+markdown-compile
                markdown-command-needs-filename nil)
  (defun my/localize-markdown-command ()
    (let* ((base (or (buffer-base-buffer) (current-buffer)))
           (file (buffer-local-value 'buffer-file-name base))
           (quarto-p
            (and file
                 (string-match-p "\\.qmd\\'" file)
                 (not (derived-mode-p 'quarto-ts-mode)))))
      (setq-local markdown-command
                  (if quarto-p
                      #'quarto-mode-markdown-command
                    #'+markdown-compile)
                  markdown-command-needs-filename quarto-p)
      (setq-default markdown-command #'+markdown-compile
                    markdown-command-needs-filename nil)))
  (add-hook 'markdown-mode-hook #'my/localize-markdown-command 90)
  (add-hook 'markdown-ts-mode-hook #'my/localize-markdown-command 90)
  (add-hook 'poly-quarto-mode-hook #'my/localize-markdown-command 90)
  (map! :map poly-quarto-mode-map
        :localleader
        :desc "Use tree-sitter Quarto" "T" #'quarto-ts-mode))

;;
;;; Popup rules for R/Help buffers
(with-eval-after-load 'ess
  (set-popup-rule! "^\\*R.*\\*$" :side 'bottom :height 0.3 :select nil :ttl nil :quit nil)
  (set-popup-rule! "^\\*help\\*$" :side 'right :width 0.33 :select t :ttl nil :quit t))

;;; --- Polymode Rmd "reverse typing" hardening ------------------------------

;; Predicate: are we in an *indirect* R code chunk buffer (not the host .Rmd)?
(defun +rmd/inner-r-chunk-p ()
  (and (buffer-base-buffer)
       (derived-mode-p 'ess-r-mode)))

;; Minor mode to mark buffers we've sanitized (gives a modeline cue, too)
(define-minor-mode +rmd-sanitized-mode
  "Minor mode indicating this buffer has been sanitized for Rmd chunk quirks."
  :init-value nil
  :lighter " ⟲Rmd"
  :keymap nil)

(defun +rmd/echo-debug-state ()
  "Quick debug: show bidi/input-method/indent/composition state."
  (interactive)
  (message "im:%s bidi-dir:%s bidi-reorder:%s vis-cursor:%s comp:%s elect-indent:%s trunc:%s"
           current-input-method
           bidi-paragraph-direction
           bidi-display-reordering
           visual-order-cursor-movement
           (if (boundp 'auto-composition-mode) auto-composition-mode 'n/a)
           (if (local-variable-p 'electric-indent-inhibit) electric-indent-inhibit 'n/a)
           truncate-lines))

;; 1) Reworked sanitizer (idempotent, more thorough, with redisplay)
(defun +rmd/sanitize-buffer (&rest _)
  "Enforce LTR, tame indentation/composition/input methods in Rmd chunk buffers."
  (when (+rmd/inner-r-chunk-p)
    ;; Don't re-apply every switch
    (unless +rmd-sanitized-mode
      ;; Input methods
      (when current-input-method (deactivate-input-method))
      (setq-local input-method-function nil)
      (setq-local default-input-method nil)

      ;; BiDi (strict LTR)
      (setq-local bidi-paragraph-direction 'left-to-right)
      (setq-local bidi-display-reordering nil)
      (setq-local bidi-inhibit-bpa t)
      (setq-local right-to-left-display nil)
      (setq-local visual-order-cursor-movement nil)

      ;; Composition / ligatures
      (when (fboundp 'auto-composition-mode) (auto-composition-mode -1))
      (setq-local composition-function-table nil)
      (when (boundp 'ligature-mode) (ignore-errors (ligature-mode -1)))

      ;; Electric indent (prevents odd newline/backtick behavior)
      (setq-local electric-indent-inhibit t)
      (when (fboundp 'electric-indent-local-mode)
        (ignore-errors (electric-indent-local-mode -1)))

      ;; Keep layout predictable
      (setq-local truncate-lines t)

      ;; Make backtick purely punctuation in code chunks (optional but helps)
      ;; (You can comment this out if you prefer ESS's native backtick semantics.)
      (let ((st (syntax-table)))
        (when (syntax-table-p st)
          (modify-syntax-entry ?` "." st))) ; "." = punctuation

      ;; Mark and refresh
      (+rmd-sanitized-mode 1)
      (force-mode-line-update)
      (redisplay))))

;; 2) ESS syntax-table workaround (optional but recommended)
;; Some setups treat backticks in ways that interact with Markdown chunk fences.
;; This ensures backticks don't start strings or quoting in inner R chunk buffers.
(defun +rmd/ess-syntax-workaround (&rest _)
  (when (+rmd/inner-r-chunk-p)
    (let ((st (syntax-table)))
      (when (syntax-table-p st)
        ;; Treat backtick as punctuation here; ESS still handles evaluation fine
        (modify-syntax-entry ?` "." st)))))

;; 3) Multi-hook strategy (init, switch, and on-mode)
(after! polymode
  ;; When the inner buffer initializes
  (add-hook 'polymode-init-inner-hook #'+rmd/sanitize-buffer)
  (add-hook 'polymode-init-inner-hook #'+rmd/ess-syntax-workaround)
  ;; Whenever polymode switches host<->chunk
  (add-hook 'polymode-after-switch-buffer-hook #'+rmd/sanitize-buffer))

;; Keep Evil sane on switches (ignore hook args)
(defun +pm/evil-normalize (&rest _)
  (when (bound-and-true-p evil-local-mode)
    (evil-normal-state)))
(after! polymode
  (add-hook 'polymode-after-switch-buffer-hook #'+pm/evil-normalize))

;; Also catch when the chunk's major mode turns on (extra safety net)
(add-hook 'ess-r-mode-hook
          (defun +rmd/sanitize-on-ess-enter ()
            (when (+rmd/inner-r-chunk-p)
              (+rmd/sanitize-buffer)
              (+rmd/ess-syntax-workaround))))

;; 4) User controls: manual fix & quick debug
(map! :map poly-markdown+r-mode-map
      :localleader
      (:prefix ("f" . "fix")
       :desc "Rmd fix: sanitize now" "r" #'+rmd/sanitize-buffer
       :desc "Rmd fix: echo debug state" "d" #'+rmd/echo-debug-state))

;; Only disable single-backtick pairing in R code (leave Markdown backticks alone)
(with-eval-after-load 'ess-r-mode
  (when (bound-and-true-p smartparens-mode)
    (sp-local-pair 'ess-r-mode "`" "`" :actions nil)))

(defun my/insert-r-assignment (&optional n)
  "Insert the R assignment operator '<-'. With prefix N, insert N copies.
Spaces are added around the operator when appropriate."
  (interactive "p")
  (let ((count (max 1 (or n 1))))
    (dotimes (_ count)
      (let* ((space-before (if (or (bolp)
                                   (looking-back "[ \t\n<]" 1))
                               "" " "))
             (space-after  (if (looking-at "[ \t\n]")
                               "" " ")))
        (insert (concat space-before "<-" space-after))))))

(defun my/org-in-r-src-block-p ()
  "Return non-nil if point is inside an Org src block of language R."
  (when (and (derived-mode-p 'org-mode)
             (org-in-src-block-p t))
    (let* ((info (org-babel-get-src-block-info 'light))
           (lang (downcase (car info))))
      (member lang '("r" "rscript")))))

(defun my/org-r-assignment-dwim ()
  "If in an Org R src block, insert '<-'; otherwise, fall back to `negative-argument'."
  (interactive)
  (if (my/org-in-r-src-block-p)
      (call-interactively #'my/insert-r-assignment)
    (call-interactively #'negative-argument)))

;; Keybindings
(after! ess-r-mode
  (map! :map ess-r-mode-map
        :i "M--" #'my/insert-r-assignment))

(after! org
  (map! :map org-mode-map
        :i "M--" #'my/org-r-assignment-dwim))

(after! polymode
  ;; Rmd (poly-markdown+r)
  (map! :map poly-markdown+r-mode-map
        :n "]r" #'polymode-next-chunk
        :n "[r" #'polymode-previous-chunk
        :n "M-n" #'polymode-next-chunk
        :n "M-p" #'polymode-previous-chunk
        :i "M-n" #'polymode-next-chunk
        :i "M-p" #'polymode-previous-chunk)
  ;; Qmd (poly-quarto)
  (after! quarto-mode
    (when (boundp 'poly-quarto-mode-map)
      (map! :map poly-quarto-mode-map
            :n "]r" #'polymode-next-chunk
            :n "[r" #'polymode-previous-chunk
            :n "M-n" #'polymode-next-chunk
            :n "M-p" #'polymode-previous-chunk
            :i "M-n" #'polymode-next-chunk
            :i "M-p" #'polymode-previous-chunk))))

(after! org
  (map! :map org-mode-map
        :n "]r" #'org-babel-next-src-block
        :n "[r" #'org-babel-previous-src-block
        :n "M-n" #'org-babel-next-src-block
        :n "M-p" #'org-babel-previous-src-block
        :i "M-n" #'org-babel-next-src-block
        :i "M-p" #'org-babel-previous-src-block))

(after! treesit
  (dolist (src '((stan
                  . ("https://github.com/WardBrian/tree-sitter-stan"
                     "v0.3.1" "grammars/stan/src"))
                 (stanfunctions
                  . ("https://github.com/WardBrian/tree-sitter-stan"
                     "v0.3.1" "grammars/stanfunctions/src"))))
    (add-to-list 'treesit-language-source-alist src))

  ;; Compile on demand. Demoted errors so a missing compiler or no network
  ;; degrades to "no Stan highlighting" instead of breaking startup.
  (dolist (lang '(stan stanfunctions))
    (unless (treesit-language-available-p lang)
      (with-demoted-errors "Stan grammar install failed: %S"
        (treesit-install-language-grammar lang)))))

(use-package! stan-ts-mode
  :when (treesit-available-p)
  :mode (("\\.stan\\'" . stan-ts-mode)
         ("\\.stanfunctions\\'" . stan-functions-ts-mode))
  :config
  (setq stan-ts-mode-indent-offset 2))

;; Bare function include files are not valid complete Stan programs. Keep this
;; more specific rule ahead of the generic .stan rule registered above.
(add-to-list 'auto-mode-alist
             '("[-_]functions\\.stan\\'" . stan-functions-ts-mode))

(set-eglot-client! 'typst-ts-mode '("tinymist" "lsp"))

(use-package! typst-ts-mode
  :mode "\\.typ\\'"
  :commands typst-ts-mc-install-grammar
  :config
  (add-hook 'typst-ts-mode-local-vars-hook
            (lambda () (when (executable-find "tinymist") (lsp!)))))

(use-package! typst-preview
  :commands (typst-preview-mode typst-preview-send-position))

(map! :after typst-ts-mode
      :map typst-ts-mode-map
      :localleader
      (:prefix ("p" . "preview")
       :desc "Toggle live preview" "p" #'typst-preview-mode
       :desc "Jump to source position in preview" "j" #'typst-preview-send-position))

;; Claude Code IDE - MCP-based integration with bidirectional Emacs communication
(use-package! claude-code-ide
  :config
  ;; CLI path (not on Emacs exec-path by default on macOS)
  (setq claude-code-ide-cli-path (expand-file-name "~/.local/bin/claude"))

  ;; Terminal backend (choose one: 'eat or 'vterm)
  (setq claude-code-ide-terminal-backend 'eat)

  ;; Display Claude buffer in a right-side window
  (setq claude-code-ide-display-buffer-action
        '((display-buffer-in-side-window)
          (side . right)
          (window-width . 0.5)))

  ;; Start MCP server automatically when launching Claude
  (setq claude-code-ide-auto-start-mcp-server t)

  ;; Enable diagnostics integration (Flycheck/Flymake)
  (setq claude-code-ide-enable-diagnostics t)

  ;; Expose Emacs' own intelligence to Claude over MCP: xref, imenu,
  ;; tree-sitter and project info. Without this the MCP server runs but
  ;; Claude gets no Emacs-side tools.
  (claude-code-ide-emacs-tools-setup))

(use-package! agent-shell
  :commands (agent-shell-pi-start-agent
             agent-shell-prompt-compose
             agent-shell-send-region
             agent-shell-send-dwim
             agent-shell-send-current-file
             agent-shell-switch-buffer
             agent-shell-interrupt
             agent-shell-restart
             agent-shell-resume-session
             agent-shell-new-worktree-shell))

(use-package! agent-shell-math-renderer
  ;; The renderer loads latex-to-svg-backend itself. Waiting for both here
  ;; would leave it deferred because nothing loads the backend independently.
  :after agent-shell
  :hook (agent-shell-mode . agent-shell-math-renderer-mode)
  :config
  (add-hook 'enable-theme-functions
            #'agent-shell-math-renderer-on-appearance-change)
  (add-hook 'after-setting-font-hook
            #'agent-shell-math-renderer-on-appearance-change))

(use-package! agent-shell-macext
  :if (eq system-type 'darwin)
  :after agent-shell
  :hook (agent-shell-mode . agent-shell-macext-setup)
  :custom
  (agent-shell-macext-file-copy-policy 'auto)
  (agent-shell-macext-notifications t)
  (agent-shell-macext-notify-current-buffer nil))

;; Search, browse, and resume saved agent-shell transcripts across projects.
(use-package! agent-recall
  :commands (agent-recall-search
             agent-recall-browse
             agent-recall-resume
             agent-recall-reindex)
  :hook (agent-shell-mode . agent-recall-track-sessions)
  :custom
  (agent-recall-search-paths (list "~/GitHub" "~/work" "~/dotfiles" org-directory))
  (agent-recall-search-function 'consult-ripgrep)
  (agent-recall-browse-sort 'modified-desc))

;; Project-grouped overview and quick preview for concurrent agent shells.
(use-package! agent-shell-hq
  :commands (agent-shell-hq-toggle agent-shell-hq-peek)
  :custom
  (agent-shell-hq-toggle-sidebar-width 46)
  (agent-shell-hq-peek-position 'right)
  (agent-shell-hq-peek-width 52)
  (agent-shell-hq-peek-height 40))

;; Stable Emacs bookmarks and Org links that resume their agent-shell session.
(use-package! agent-shell-links
  :after agent-shell
  :config
  (agent-shell-links-bookmark-setup)
  (after! ol
    (org-link-set-parameters
     "agent-shell"
     :follow #'agent-shell-links-org-follow
     :store #'agent-shell-links-org-store)))

(load! "lisp/pi-edit")

(map! :after markdown-mode
      :map markdown-mode-map
      :localleader
      :desc "PI edit" "E" pi-edit-command-map)
(map! :after markdown-ts-mode
      :map markdown-ts-mode-map
      :localleader
      :desc "PI edit" "E" pi-edit-command-map)
(map! :after quarto-ts-mode
      :map quarto-ts-mode-map
      :localleader
      :desc "PI edit" "E" pi-edit-command-map)
(map! :after quarto-mode
      :map poly-quarto-mode-map
      :localleader
      :desc "PI edit" "E" pi-edit-command-map)

(defun my/pi-send-region (beg end)
  "Send region BEG..END to the pi TUI in the tmux pane tagged @ai."
  (interactive "r")
  (let ((script (expand-file-name "~/.local/bin/tmux-ai-send"))
        (text (format "%s:%d-%d\n```%s\n%s\n```\n"
                      (if buffer-file-name
                          (file-relative-name buffer-file-name (doom-project-root))
                        (buffer-name))
                      (line-number-at-pos beg)
                      (line-number-at-pos end)
                      (string-remove-suffix "-mode" (symbol-name major-mode))
                      (buffer-substring-no-properties beg end))))
    (with-temp-buffer
      (insert text)
      (unless (zerop (call-process-region (point-min) (point-max) script nil nil))
        (user-error "No tmux pane tagged @ai (open one with tmux prefix+a)")))
    (deactivate-mark)
    (message "Sent %d lines to pi" (count-lines beg end))))

;; Vertico configuration
(after! vertico
  ;; Show more candidates
  (setq vertico-count 20)
  
  ;; Grow and shrink the Vertico minibuffer
  (setq vertico-resize t)
  
  ;; Enable cycling for `vertico-next' and `vertico-previous'
  (setq vertico-cycle t)
  
  ;; Improve directory navigation
  (define-key vertico-map (kbd "RET") #'vertico-directory-enter)
  (define-key vertico-map (kbd "DEL") #'vertico-directory-delete-char)
  (define-key vertico-map (kbd "M-DEL") #'vertico-directory-delete-word))

;; Persist history over Emacs restarts with savehist
(use-package! savehist
  :init
  (savehist-mode))

;; Orderless completion style (already loaded by Doom with corfu +orderless)
(after! orderless
  ;; Configure orderless matching styles
  (setq orderless-matching-styles '(orderless-regexp
                                    orderless-initialism
                                    orderless-prefixes
                                    orderless-flex)))

;; Marginalia - annotations in the minibuffer (already included with Doom)
(after! marginalia
  ;; Show absolute dates in file listings
  (setq marginalia-max-relative-age 0)
  ;; Align annotations to the right
  (setq marginalia-align 'right))

;; Corfu keybindings for Evil mode compatibility
(after! corfu
  ;; Make sure Corfu navigation works in Evil insert mode
  (define-key corfu-map (kbd "C-n") #'corfu-next)
  (define-key corfu-map (kbd "C-p") #'corfu-previous)
  (define-key corfu-map (kbd "C-j") #'corfu-next)
  (define-key corfu-map (kbd "C-k") #'corfu-previous)
  (define-key corfu-map (kbd "TAB") #'corfu-complete)
  (define-key corfu-map (kbd "RET") #'corfu-insert)
  (define-key corfu-map (kbd "C-g") #'corfu-quit)
  
  ;; Optional: Add scrolling for documentation
  (define-key corfu-map (kbd "M-d") #'corfu-info-documentation)
  (define-key corfu-map (kbd "M-l") #'corfu-info-location))

;; Command palette keybindings for easier command discovery
(map! :leader
      :desc "M-x with history" "?" #'execute-extended-command
      :desc "Search commands" "s c" #'helpful-command)

;; Which-key configuration
(after! which-key
  ;; Show which-key popup faster
  (setq which-key-idle-delay 0.5)  ; Default is 1.0
  
  ;; Allow longer descriptions
  (setq which-key-max-description-length 40)
  
  ;; Show which-key at bottom with max 4 lines
  (setq which-key-popup-type 'side-window
        which-key-side-window-location 'bottom
        which-key-side-window-max-height 0.25)
  
  ;; Sort alphabetically within each prefix
  (setq which-key-sort-order 'which-key-key-order-alpha)
  
  ;; Add custom prefixes for better descriptions
  (which-key-add-key-based-replacements
    "SPC p" "projectile"
    "SPC g" "git"
    "SPC f" "file"
    "SPC b" "buffer"
    "SPC w" "window"
    "SPC t" "toggle"
    "SPC o" "open"
    "SPC s" "search"
    "SPC c" "code"
    "SPC n" "notes"
    "SPC i" "insert"))

;; Projectile configuration
(after! projectile
  ;; Set project search paths
  (setq projectile-project-search-path '("~/Projects/" "~/Code/" "~/.config/"))

  ;; Ignore certain directories globally
  (add-to-list 'projectile-globally-ignored-directories "node_modules")
  (add-to-list 'projectile-globally-ignored-directories ".venv")
  (add-to-list 'projectile-globally-ignored-directories "__pycache__")

  ;; Enable caching for better performance
  (setq projectile-enable-caching t)

  ;; Sort files by recently opened
  (setq projectile-sort-order 'recently-active)

  ;; Add org-directory as a known project
  (projectile-add-known-project org-directory)

  ;; Recognize directories with .projectile files as projects
  (add-to-list 'projectile-project-root-files ".projectile")

  )

;; Key bindings (Doom already sets up SPC p prefix)
;; Most useful commands:
;; SPC p p   - Switch to project
;; SPC p f   - Find file in project
;; SPC p r   - Recent project files
;; SPC p g   - Grep in project
;; SPC p c   - Compile project
;; SPC p t   - Test project

;; Workspace configuration
(after! +workspaces
  ;; Don't auto-create/switch workspaces when switching projects
  ;; This keeps you in the current workspace when you use SPC p p to switch to another project
  ;; If you want a fresh workspace for a project, create it manually with SPC TAB n
  (setq +workspaces-on-switch-project-behavior nil))

;; Configure indent-bars
(use-package! indent-bars
  :config
  (setq indent-bars-treesit-support t
        indent-bars-no-descend-string t
        indent-bars-treesit-ignore-blank-lines-types '("module")
        indent-bars-treesit-wrap '((python argument_list parameters ; for python
                                           list list_comprehension
                                           dictionary dictionary_comprehension
                                           parenthesized_expression subscript))
        indent-bars-pattern "."
        indent-bars-width-frac 0.1
        indent-bars-pad-frac 0.1
        indent-bars-zigzag nil
        indent-bars-color-by-depth nil
        indent-bars-highlight-current-depth nil
        indent-bars-display-on-blank-lines nil))

;; diff-hl: skip TRAMP/remote files. Doom's :ui vc-gutter already limits
;; diff-hl to version-controlled buffers, so no custom guard is needed.
(after! diff-hl
  (setq diff-hl-disable-on-remote t))

;; Configure vterm to use fish shell
(after! vterm
  ;; Detect fish shell location based on OS
  (setq vterm-shell
        (cond
         ;; macOS with Homebrew (Apple Silicon)
         ((and (featurep :system 'macos)
               (file-exists-p "/opt/homebrew/bin/fish"))
          "/opt/homebrew/bin/fish")
         ;; macOS with Homebrew (Intel)
         ((and (featurep :system 'macos)
               (file-exists-p "/usr/local/bin/fish"))
          "/usr/local/bin/fish")
         ;; Linux - use system fish or fallback to bash
         ((executable-find "fish")
          (executable-find "fish"))
         ;; Fallback to system default shell
         (t (getenv "SHELL"))))

  ;; Fish-compatible prompt regex (works for bash/zsh too)
  (setq vterm-shell-prompt-regexp "^[^#$%>\n]*[#$%>] *")

  ;; Ensure vterm uses login shell
  (setq vterm-kill-buffer-on-exit t)

  ;; Optional: Set buffer name format
  (setq vterm-buffer-name-string "vterm %s"))

(use-package! ghostel
  :commands ghostel
  :init
  (setq ghostel-shell
        (or (executable-find "fish")
            (getenv "SHELL"))))

(use-package! evil-ghostel
  :after (ghostel evil)
  :hook (ghostel-mode . evil-ghostel-mode))

;; Define the quick gptel function first
(defun my/gptel-quick ()
  "Start gptel without prompting for buffer name."
  (interactive)
  (require 'gptel)
  (let ((buffer (get-buffer-create "*OpenCode*")))
    (with-current-buffer buffer
      (unless (eq major-mode 'org-mode)
        (org-mode))
      (gptel-mode 1))
    (pop-to-buffer buffer)))

;; Load environment variables from .env file (not in version control)
(defun load-env-file (file)
  "Load environment variables from FILE."
  (when (file-exists-p file)
    (with-temp-buffer
      (insert-file-contents file)
      (goto-char (point-min))
      (while (not (eobp))
        (when (looking-at "^\\([^#\n][^=\n]*\\)=\\(.*\\)$")
          (let ((key (match-string 1))
                (value (match-string 2)))
            (setenv key value)))
        (forward-line 1)))))

(load-env-file (expand-file-name ".env" doom-user-dir))

;; Configure gptel to use OpenAI GPT-4o
(after! gptel
  ;; Set default buffer name
  (setq gptel-default-mode 'org-mode)

  ;; Configure OpenAI backend (default, but explicit for clarity)
  (setq gptel-backend (gptel-make-openai "OpenAI"
                                         :host "api.openai.com"
                                         :endpoint "/v1/chat/completions"
                                         :stream t
                                         :key (getenv "OPENAI_API_KEY")
                                         :models '(gpt-5 gpt-5-mini)))

  ;; Set GPT-5 as default model (latest and most capable)
  (setq gptel-model "gpt-5"))

;; Add gptel-magit integration
(use-package! gptel-magit
  :after (gptel magit)
  :hook (magit-mode . gptel-magit-install))

;; Unified AI assistant keybindings under SPC k.
;; Claude Code and pi get parallel bindings, so the same key means the same
;; thing whichever agent you are driving: r = send region, b = switch to its
;; buffer, R = resume, k = stop.
(map! :leader
      (:prefix ("k" . "AI")

       (:prefix ("c" . "claude code")
        :desc "Menu (transient)"       "c" #'claude-code-ide-menu
        :desc "Start in project"       "o" #'claude-code-ide
        :desc "Toggle window"          "t" #'claude-code-ide-toggle
        :desc "Send region as @-ref"   "r" #'claude-code-ide-insert-at-mentioned
        :desc "Send prompt"            "s" #'claude-code-ide-send-prompt
        :desc "Continue conversation"  "C" #'claude-code-ide-continue
        :desc "Resume session"         "R" #'claude-code-ide-resume
        :desc "Switch to buffer"       "b" #'claude-code-ide-switch-to-buffer
        :desc "List sessions"          "l" #'claude-code-ide-list-sessions
        :desc "Check status"           "?" #'claude-code-ide-check-status
        :desc "Stop session"           "k" #'claude-code-ide-stop)

       (:prefix ("p" . "pi")
        :desc "Start pi agent"         "p" #'agent-shell-pi-start-agent
        :desc "Compose prompt"         "c" #'agent-shell-prompt-compose
        :desc "Send region"            "r" #'agent-shell-send-region
        :desc "Send dwim"              "s" #'agent-shell-send-dwim
        :desc "Send current file"      "f" #'agent-shell-send-current-file
        :desc "Switch to shell"        "b" #'agent-shell-switch-buffer
        :desc "Resume session"         "R" #'agent-shell-resume-session
        :desc "New worktree shell"     "w" #'agent-shell-new-worktree-shell
        :desc "Interrupt"              "i" #'agent-shell-interrupt
        :desc "Restart"                "k" #'agent-shell-restart
        :desc "Send region to tmux pi" "t" #'my/pi-send-region
        :desc "Agent shell HQ"         "h" #'agent-shell-hq-toggle
        :desc "Peek at agent shells"   "P" #'agent-shell-hq-peek
        :desc "Browse transcripts"     "l" #'agent-recall-browse
        :desc "Search transcripts"     "/" #'agent-recall-search
        :desc "Resume transcript"      "u" #'agent-recall-resume)

       (:prefix ("g" . "gptel")
        :desc "Quick chat"             "g" #'my/gptel-quick
        :desc "Menu"                   "m" #'gptel-menu
        :desc "Send"                   "s" #'gptel-send)))

;; Global entry point to the Claude transient, independent of the leader.
(map! :n "C-c c m" #'claude-code-ide-menu
      :i "C-c c m" #'claude-code-ide-menu
      :v "C-c c m" #'claude-code-ide-menu)

;; Set terminal before eee loads - detect available terminal
(setq ee-terminal-command
      (cond
       ((executable-find "ghostty") "ghostty")
       ((executable-find "kitty") "kitty")
       ((executable-find "alacritty") "alacritty")
       ((and (featurep :system 'macos) (executable-find "iterm")) "iterm")
       (t "xterm")))  ; fallback

;; Autoload eee commands (Emacs will load eee when first invoked)
(autoload 'ee-yazi "eee" nil t)
(autoload 'ee-yazi-project "eee" nil t)

(map! :leader
      (:prefix-map ("o" . "open")
       :desc "Open Yazi" "y" #'ee-yazi
       :desc "Open Yazi (project)" "Y" #'ee-yazi-project))

;; GitHub Copilot configuration
(use-package! copilot
  :commands (copilot-mode copilot-diagnose copilot-login)
  :bind (:map copilot-completion-map
              ("<tab>" . 'copilot-accept-completion)
              ("TAB" . 'copilot-accept-completion)
              ("C-TAB" . 'copilot-accept-completion-by-word)
              ("C-<tab>" . 'copilot-accept-completion-by-word))
  :config
  ;; Disable copilot in specific modes if needed
  (add-to-list 'copilot-disable-predicates #'company--active-p)

  ;; Set copilot to use Node.js from PATH
  (setq copilot-node-executable (executable-find "node"))

  ;; Optional: reduce copilot idle delay for faster suggestions
  (setq copilot-idle-delay 0.5)

  ;; Silence copilot's indentation warning; its defaults are fine.
  (setq copilot-indent-offset-warning-disable t))

;; Copilot sits under the same SPC k AI prefix, but as its own subgroup:
;; a flat "p" here would shadow the whole SPC k p (pi) keymap.
(map! :leader
      (:prefix ("k" . "AI")
       (:prefix ("o" . "copilot")
        :desc "Toggle Copilot"   "t" #'copilot-mode
        :desc "Copilot diagnose" "d" #'copilot-diagnose
        :desc "Copilot login"    "l" #'copilot-login)))

;; Citar - Citation management
(after! citar
  ;; Set bibliography files
  (setq citar-bibliography (list (expand-file-name "bibliography.bib" org-directory)))

  ;; Set default cite format
  (setq org-cite-global-bibliography citar-bibliography)

  ;; Enable citar-embark integration
  (when (featurep 'citar-embark)
    (citar-embark-mode 1)))

;; Configure org-cite
(after! oc
  (require 'oc-csl)  ; citation style language support
  (require 'oc-biblatex))  ; biblatex support

;;; Global Flyspell toggle (all buffers at once; text=full words, code=comments/strings).
;;; Doom also provides a per-buffer toggle on `SPC t s'.
(defvar my/spell-global-enabled nil)
(defun my/apply-spell-to-buffer ()
  (cond ((derived-mode-p 'text-mode)
         (flyspell-mode (if my/spell-global-enabled 1 -1)))
        ((and my/spell-global-enabled (derived-mode-p 'prog-mode))
         (flyspell-prog-mode))
        ((bound-and-true-p flyspell-mode) (flyspell-mode -1))))
(defun my/toggle-spell-checking ()
  "Toggle Flyspell across all current and future buffers."
  (interactive)
  (setq my/spell-global-enabled (not my/spell-global-enabled))
  (if my/spell-global-enabled
      (add-hook 'after-change-major-mode-hook #'my/apply-spell-to-buffer)
    (remove-hook 'after-change-major-mode-hook #'my/apply-spell-to-buffer))
  (dolist (buf (buffer-list)) (with-current-buffer buf (my/apply-spell-to-buffer)))
  (message "Spell checking %s globally" (if my/spell-global-enabled "ENABLED" "disabled")))
;; `:prefix-map' so this adds to Doom's toggle map instead of replacing it.
(map! :leader
      (:prefix-map ("t" . "toggle")
       :desc "Toggle spell checking globally" "S" #'my/toggle-spell-checking))

;; Auto-revert buffers when files change on disk
(global-auto-revert-mode 1)

;; Also auto-revert dired buffers
(setq global-auto-revert-non-file-buffers t)

;; Use file notifications (faster and less CPU than polling)
(setq auto-revert-use-notify t)

;; Fallback polling interval when notifications unavailable (in seconds)
(setq auto-revert-interval 5)

;; Suppress auto-revert messages
(setq auto-revert-verbose nil)

;; Fix file-notify errors by ensuring proper handlers
(setq file-notify-debug nil)

;; Fix frameset window management issues
(setq frameset-filter-alist
      (append '((window-atom . :never)
                (window-side . :never)
                (window-parameters . :never))
              frameset-filter-alist))

;; Better window management for side windows
(setq window-sides-slots '(nil nil nil 1))

;; Disable desktop restoration of window configurations
;; This prevents frameset errors on startup
(setq desktop-restore-frames nil)
(setq desktop-restore-in-current-display t)
(setq desktop-restore-forces-onscreen nil)

;; Configure spell checking
(setq ispell-program-name "hunspell")
(setq ispell-local-dictionary "en_US")
(setq ispell-local-dictionary-alist
      '(("en_US" "[[:alpha:]]" "[^[:alpha:]]" "[']" nil ("-d" "en_US") nil utf-8)))

;; Set default dictionary
(setq ispell-dictionary "en_US")

;; Hunspell setup
(when (executable-find "hunspell")
  (setq ispell-program-name "hunspell")
  (setq ispell-dictionary "en_US")
  (setq ispell-personal-dictionary "~/.hunspell_personal"))
