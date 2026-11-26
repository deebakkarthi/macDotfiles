;; -*- lexical-binding: t; -*-
;; Variables are locally scoped

(require 'package)

(setq package-user-dir (expand-file-name "elpa" user-emacs-directory))

 ;; ELPA and NonGNU ELPA are default in Emacs28
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))

 ;; w/o this Emacs freezes when refreshing ELPA
(setq gnutls-algorithm-priority "NORMAL:-VERS-TLS1.3")

(package-initialize)
(setq package-enable-at-startup nil)

(require 'use-package)
(setq use-package-always-ensure t)
(setq use-package-verbose nil)
(setq use-package-compute-statistics t)

(use-package gcmh
  :diminish gcmh-mode
  :config
  (setq gcmh-idle-delay 5
        gcmh-high-cons-threshold (* 16 1024 1024))  ; 16mb
  (gcmh-mode 1))

(add-hook 'emacs-startup-hook
          (lambda ()
	    ;; Default value for `gc-cons-percentage'
            (setq gc-cons-percentage 0.1)))

(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs ready in %s with %d garbage collections."
                     (format "%.2f seconds"
                             (float-time
                              (time-subtract after-init-time before-init-time)))
                     gcs-done)))

(use-package no-littering)

(no-littering-theme-backups)

(setq visible-bell nil)
(column-number-mode)
(global-display-line-numbers-mode t)

;; Turn off soft wrap
(setq visual-line-mode nil)
;; Turn off hard wrap
(auto-fill-mode -1)
;; Don't truncate lines. Let them go off screen
(set-default 'truncate-lines t)
(set-default 'truncate-partial-width-windows nil)


(setopt display-fill-column-indicator-column 80)
;; I want this on all the buffers
(global-display-fill-column-indicator-mode)

;; A frame is OS window. What you would call a "pane" is what emacs
;; considers a window.
(set-face-attribute 'default nil :family "IosevkaTerm Nerd Font Mono"
		    :height 190 :weight 'regular)

;; Disable the damn thing by making it disposable.
(setq custom-file (make-temp-file "emacs-custom-"))

(use-package evil
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-want-C-i-jump nil)
  :config
  (evil-mode 1)
  (define-key evil-insert-state-map (kbd "C-g") 'evil-normal-state)
  (define-key evil-insert-state-map (kbd "C-h") 'evil-delete-backward-char-and-join)

  ;; Use visual line motions even outside of visual-line-mode buffers
  (evil-global-set-key 'motion "j" 'evil-next-visual-line)
  (evil-global-set-key 'motion "k" 'evil-previous-visual-line)

  (evil-set-initial-state 'messages-buffer-mode 'normal)
  (evil-set-initial-state 'dashboard-mode 'normal))

(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

(use-package org
  :ensure nil ;; Don't have to install, it is built in now
  :config
  ;; When in a heading M-RET creates a new heading without splitting the OG one
  (setq org-M-RET-may-split-line '((default . nil)))

  ;; When M-RET is invoked in content written after a heading, create the
  ;; new heading AFTER the content instead of after the heading
  (setq org-insert-heading-respect-content t)

  ;; Only use tasks.org
  (setq org-agenda-files '(
			   "~/Documents/org/agenda/INBOX.org"
			   "~/Documents/org/agenda/TODO.org"
			   "~/Documents/org/agenda/WAIT.org"
			   "~/Documents/org/agenda/PROJECTS.org"
			   "~/Documents/org/agenda/SOMEDAY.org"
			   ))

  (setq org-outline-path-complete-in-steps t)
  (setq org-refile-use-outline-path 'file) 

  (setq org-refile-targets '(
			     ("~/Documents/org/agenda/TODO.org" . (:maxlevel . 1))
			     )
	)

  ;; The state changes are logged into a `drawer' instead of polluting
  ;; the content
  (setq org-log-done 'time)
  (setq org-log-into-drawer t)
  (keymap-global-set "C-c l" #'org-store-link)
  (keymap-global-set "C-c a" #'org-agenda)
  (keymap-global-set "C-c c"
		  (lambda () (interactive) (org-capture nil "t"))
		  )
  (setq org-return-follows-link t)

  (setq org-capture-templates
	'(("t" "TODO" entry (file "~/Documents/org/agenda/INBOX.org")
           "* TODO %?\n"))
	)

  ;; Don't display done tasks in agenda view
  (setq org-agenda-skip-scheduled-if-done t)
  (setq org-agenda-skip-deadline-if-done t)
  )

(setq org-todo-keywords
      '((sequence "TODO(t)" "|" "CANCEL(c!)" "DONE(d!)")))

(use-package denote
  :ensure t
  :hook (dired-mode . denote-dired-mode)
  :bind
  (("C-c n n" . denote)
   ("C-c n r" . denote-rename-file)
   ("C-c n l" . denote-link)
   ("C-c n b" . denote-backlinks)
   ("C-c n d" . denote-dired)
   ("C-c n g" . denote-grep))
  :config
  (setq denote-directory (expand-file-name "~/Documents/org/"))
  (setq denote-sort-dired-extra-prompts nil)
  (setq denote-sort-dired-default-sort-component 'title)
  (setq denote-sort-dired-default-reverse-sort 1)
  (setq denote-date-format "%FT%T%z")
  

  ;; Automatically rename Denote buffers when opening them so that
  ;; instead of their long file name they have, for example, a literal
  ;; "[D]" followed by the file's title.  Read the doc string of
  ;; `denote-rename-buffer-format' for how to modify this.
  (denote-rename-buffer-mode 1))

(use-package ef-themes)
(ef-themes-select 'ef-dark)

(ef-themes-with-colors
  (custom-set-faces
   `(fill-column-indicator ((,c :height 1.0
				:background ,magenta
				:foreground ,magenta)))))



(use-package nerd-icons
  :ensure t)
(use-package nerd-icons-dired
  :ensure t
  :if (display-graphic-p)
  :hook
  (dired-mode . nerd-icons-dired-mode))


;; Completion
(use-package vertico
  :ensure t
  :init
  (vertico-mode))

; Minibuffer completion
(use-package marginalia
  :ensure t
  :init
  (marginalia-mode))

(setq insert-directory-program "gls")
(use-package dired
  :ensure nil
  :custom ((dired-listing-switches "-al --group-directories-first")
	   (dired-use-ls-dired t)
	   )
  )

(when (memq window-system '(mac ns x))
  (exec-path-from-shell-initialize))

(require 'epa-file)
(epa-file-enable)
(setq epa-file-select-keys nil)
