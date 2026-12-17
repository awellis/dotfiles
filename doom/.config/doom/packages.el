;; -*- no-byte-compile: t; -*-
;;; $DOOMDIR/packages.el

;; To install a package with Doom you must declare them here and run 'doom sync'
;; on the command line, then restart Emacs for the changes to take effect -- or


;; To install SOME-PACKAGE from MELPA, ELPA or emacsmirror:
;; (package! some-package)

;; To install a package directly from a remote git repo, you must specify a
;; `:recipe'. You'll find documentation on what `:recipe' accepts here:
;; https://github.com/radian-software/straight.el#the-recipe-format
;; (package! another-package
;;   :recipe (:host github :repo "username/repo"))

;; If the package you are trying to install does not contain a PACKAGENAME.el
;; file, or is located in a subdirectory of the repo, you'll need to specify
;; `:files' in the `:recipe':
;; (package! this-package
;;   :recipe (:host github :repo "username/repo"
;;            :files ("some-file.el" "src/lisp/*.el")))

;; If you'd like to disable a package included with Doom, you can do so here
;; with the `:disable' property:
;; (package! builtin-package :disable t)

;; You can override the recipe of a built in package without having to specify
;; all the properties for `:recipe'. These will inherit the rest of its recipe
;; from Doom or MELPA/ELPA/Emacsmirror:
;; (package! builtin-package :recipe (:nonrecursive t))
;; (package! builtin-package-2 :recipe (:repo "myfork/package"))

;; Specify a `:branch' to install a package from a particular branch or tag.
;; This is required for some packages whose default branch isn't 'master' (which
;; our package manager can't deal with; see radian-software/straight.el#279)
;; (package! builtin-package :recipe (:branch "develop"))

;; Use `:pin' to specify a particular commit to install.
;; (package! builtin-package :pin "1a2b3c4d5e")


;; Doom's packages are pinned to a specific commit and updated from release to
;; release. The `unpin!' macro allows you to unpin single packages...
;; (unpin! pinned-package)
;; ...or multiple packages
;; (unpin! pinned-package another-pinned-package)
;; ...Or *all* packages (NOT RECOMMENDED; will likely break things)
;; (unpin! t)
(package! catppuccin-theme :recipe (:host github :repo "catppuccin/emacs")) 
;; Disable the dead `nose' Python test runner Doom bundles; its unmaintained
;; nose.el does (require 'cl), triggering "Package cl is deprecated". Use pytest.
(package! nose :disable t)
(package! transient)  ; Ensure transient is available
(package! eat :recipe (:host codeberg :repo "akib/emacs-eat"))  ; Terminal emulator for claude-code
(package! ghostel)
(package! evil-ghostel)
(package! lean4-mode
  :recipe (:host github
           :repo "leanprover-community/lean4-mode"
           :files ("*.el" "data")))
(package! aider :recipe (:host github :repo "tninja/aider.el"))
;; First-class Quarto editing under active local development.  Keep
;; quarto-emacs installed as a Polymode fallback during migration.
(package! quarto-ts-mode
  :recipe (:local-repo "/Users/andrew/GitHub/dev/quarto-ts-mode"
           :build (:not compile)))
(package! quarto-emacs :recipe (:host github :repo "quarto-dev/quarto-emacs"))
;; Claude Code IDE - MCP-based integration with LSP, treesitter, and ediff
(package! claude-code-ide
  :recipe (:host github :repo "manzaltu/claude-code-ide.el"))

;; (package! claude-code
;;   :recipe (:host github :repo "stevemolitor/claude-code.el"))
;; (package! monet
;;   :recipe (:host github :repo "stevemolitor/monet"))
(package! indent-bars
  :recipe (:host github :repo "jdtsmith/indent-bars"))
(package! gptel)
(package! gptel-magit)
(package! org-make-toc)
(package! org-fragtog)
(package! eee
  :recipe (:host github :repo "eval-exec/eee.el"
           :files (:defaults "*.el" "*.sh")))
(package! copilot
  :recipe (:host github :repo "copilot-emacs/copilot.el" :files ("*.el")))
(package! acp :recipe (:host github :repo "xenodium/acp.el"))
;; shell-maker pulls in let-completion, which is newly on MELPA; pin it
;; explicitly so straight doesn't rely on a stale local recipe cache.
(package! let-completion :recipe (:host github :repo "gggion/let-completion.el"))
(package! agent-shell :recipe (:host github :repo "xenodium/agent-shell"))
(package! ob-agent-shell :recipe (:host github :repo "eddof13/ob-agent-shell"))
(package! latex-to-svg-backend
  :recipe (:host github :repo "alberti42/latex-to-svg-backend"))
(package! agent-shell-math-renderer
  :recipe (:host github :repo "alberti42/agent-shell-math-renderer"))
(package! agent-recall
  :recipe (:host github :repo "Marx-A00/agent-recall"))
(package! agent-shell-hq
  :recipe (:host github :repo "SreenivasVRao/agent-shell-hq"
           :files ("*.el")))
(package! agent-shell-links
  :recipe (:host github :repo "ultronozm/agent-shell-links.el"))
(when (eq system-type 'darwin)
  (package! agent-shell-macext
    :recipe (:host github :repo "cxa/agent-shell-macext")))
;; Draw into org from a browser (tldraw canvas served over the LAN).
;; Explicit recipe mirroring MELPA's: the local straight recipe cache predates
;; org-draw's MELPA listing, and the shipped web/canvas.html must be installed.
(package! org-draw
  :recipe (:host github :repo "larrasket/org-draw"
           :files (:defaults ("web" "web/canvas.html"))))
;; Stan (mc-stan.org): tree-sitter major mode for .stan / .stanfunctions,
;; using the same grammar as the nvim and helix configs in this repo.
(package! stan-ts-mode)

(package! typst-ts-mode
  :recipe (:host codeberg :repo "meow_king/typst-ts-mode" :branch "main"))
(package! typst-preview
  :recipe (:host github :repo "havarddj/typst-preview.el"))
