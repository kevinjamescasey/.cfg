;;; package --- Summary
;;; Commentary:
;; my configuration
;;; Code:

(print (concat "System type:"  (symbol-name system-type)))


                                        ;stop frame from being suspended
(global-set-key (kbd "C-x C-z") 'repeat)
(global-set-key (kbd "C-z") 'repeat)

                                        ;stop macro thing from accidentally popping up all the time when trying to kill a buffer
(global-set-key (kbd "C-x  C-k") 'kill-buffer)

;;dash.el is required for -first
;;-first is used to choose the first command in the list that exists
;;this allows my-config to still work ok even if a particular package is not installed
;;this is helpful when switching between spacemacs, doom, vanilla, etc.
(require 'dash)

;;A few of the  endless completion/suggestion tools available:
;; company helm ido ivy vertico counsel consult
;;
;;completing-read (mini-buffer): helm, ido, ivy, vertico, counsel, consut
;;completion-at-point (regular buffers):
;;  UI: company (company-complete seems to launch it), corfu
;;  completion-at-point (provides the suggestions): company (view company-backends variable to see engines), various language modes, cape, LSPs

;;replacements for switch-to-buffer (C-x b)
                                        ;ido-switch-buffer
                                        ;helm-buffers-list
                                        ;counsel-switch-buffer
                                        ;ivy/switch-workspace-buffer never used
                                        ;ivy/switch-buffer
                                        ;vertico/switch-workspace-buffer
                                        ;consult-buffer
(global-set-key (kbd "C-x b") (-first 'fboundp '(+vertico/switch-workspace-buffer helm-buffers-list counsel-switch-buffer switch-to-buffer)))

(setq helm-buffer-max-length nil) ;buffer name column width as wide as the longest name instead of the default 20 width
                                        ;mode-line-other buffer can be used to switch to most recent buffer without a prompt for selection

;;replacements for find-file (C-x f)
                                        ;spacemacs/helm-find-files
                                        ;helm-find-files
                                        ;counsel-find-file
                                        ;ido-find-files

(global-set-key (kbd "C-x C-f") (-first 'fboundp '(ido-find-file counsel-find-file helm-find-files find-file)))


;;replacements for execute-extended-command (M-x)
                                        ;helm-M-x
                                        ;counsel-M-xhk

;; Use C-SPC in place of C-x
(global-set-key (kbd "C-SPC") (copy-keymap ctl-x-map))

;;searching
                                        ;dead-grep
                                        ;helm-occur find in current buffer
                                        ;helm-rg grep current directory
                                        ;counsel-rg grep current directory
                                        ;consel-locate
                                        ;swiper
                                        ;swiper-helm

(add-hook 'helm-minibuffer-set-up-hook (progn (setq helm-echo-input-in-header-line t)))

                                        ;make redo work in Doom
(if (fboundp 'after!)
    (after! undo-fu
      (map! :map undo-fu-mode-map "C-?" #'undo-fu-only-redo)))

                                        ;make buffer switching commands work consistently
                                        ;https://emacs.stackexchange.com/questions/64001/why-do-many-buffer-switching-commands-in-doom-emacs-skip-over-buffers-that-aren
(setq doom-unreal-buffer-functions '(minibufferp))

(global-set-key (kbd "M-n") 'scroll-up-command)
(global-set-key (kbd "M-p") 'scroll-down-command)

(define-key input-decode-map [?\C-m] [C-m]) ;distinguish C-m from RET
(define-key input-decode-map [?\C-i] [C-i]) ;distinguish C-i from TAB


(print "loading my-mode.el")
(load-file "~/.emacs.d.mine/my-mode.el")

(print "loading my-cli.el")
(load-file "~/.emacs.d.mine/my-cli.el")

(setq mac-right-option-modifier 'left)

(print "Configuring less crucial things")

(print "loading my-ibuffer.el")
(load-file "~/.emacs.d.mine/my-ibuffer.el")
                                        ;(define-key ibuffer-mode-map "o" 'ibuffer-visit-buffer-other-window-noselect)
(add-hook 'ibuffer-mode-hook
          '(lambda ()
             (define-key ibuffer-mode-map "o" 'ibuffer-visit-buffer-other-window-noselect)
                                        ;(define-key ibuffer-mode-map "?" 'hydra-ibuffer-main/body)
             ))

(print "loading open-file-at-point.el")
(load-file "~/.emacs.d.mine/open-file-at-point.el")



(if (boundp `dired-mode-map)
    (print "dired-mode-map is bound")
  (print "dired-mode-map is NOT bound"))
(add-hook 'dired-mode-hook
	  '(lambda ()
             (define-key dired-mode-map "o" 'dired-display-file)))



;; use letters instead of numbers for ace-window
(setq aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l))


(setf epa-pinentry-mode 'loopback); make gpg prompt for passphrase

(defun display-prefix (arg)
  "Display the value of the raw prefix ARG."
  (interactive "P")
  (message "%s" arg))

(defun shrug ()
  (interactive)
  (insert "¯\\_(ツ)_/¯"))


(defun search-all-buffers (regexp)
  "Search for REGEXP in all buffers."
  (interactive "sRegex: ")
                                        ; third  argument is the same as a prefix arg interactively
  (multi-occur-in-matching-buffers "." regexp t))

                                        ;https://stackoverflow.com/a/9411825
(defun copy-buffer-file-name-as-kill (choice)
  "Copies all or part of the name of the buffer's file path to the kill-ring."
                                        ;(interactive "cCopy (b) buffer name, (m) buffer major mode, (f) full buffer-file path, (d) buffer-file directory, (n) buffer-file basename")
  (interactive "cCopy (f) file name, (d) directory, (a) absolute path, (p) relative to project, (h) relative to home")
  (let ((new-kill-string)
        (name (if (eq major-mode 'dired-mode)
                  (dired-get-filename)
                (or (buffer-file-name) ""))))
    (cond ((eq choice ?a)
           (setq new-kill-string name))
          ((eq choice ?f)
           (setq new-kill-string (file-name-nondirectory name)))
          ((eq choice ?d)
           (setq new-kill-string (file-name-directory name)))
          ((eq choice ?p)
           (setq new-kill-string (file-relative-name name (projectile-project-root))))
          ((eq choice ?h)
           (setq new-kill-string (concat "~/" (file-relative-name name "~"))))
          ;; ((eq choice ?b)
          ;;  (setq new-kill-string (buffer-name)))
          ;; ((eq choice ?m)
          ;;  (setq new-kill-string (format "%s" major-mode)))
          (t (message "Quit")))
    (when new-kill-string
      (message "%s copied" new-kill-string)
      (kill-new new-kill-string))))

;; this only works when called directly.
;; refreshig status within Magit buffer doesn't work. other operations (like stage) don't work
(defun my/magit-status-dotfiles ()
  "Open Magit status for custom dotfiles repository."
  (interactive)
  (let* ((home (expand-file-name "~"))
         (magit-git-global-arguments
          (append (list (concat "--git-dir=" home "/.cfg")
                        (concat "--work-tree=" home))
                  magit-git-global-arguments)))
    (magit-status home)))


(require 'treemacs)
(defun my/treemacs-unique-project-name (root)
  (let* ((projects (treemacs-workspace->projects
                    (treemacs-current-workspace)))
         (used-names (mapcar #'treemacs-project->name projects))
         (base (file-name-nondirectory (directory-file-name root)))
         (name base)
         (n 2))
    (while (member name used-names)
      (setq name (format "%s (%d)" base n)
            n (1+ n)))
    name))
(defun my/treemacs-find-and-ensure-project ()
  "Show the current file in Treemacs and focus it.
If the file's project is missing from the active workspace, add it automatically."
  (interactive)
  (if-let ((current-path (or (buffer-file-name)
                             (and (eq major-mode 'dired-mode)
                                  (or (ignore-errors (dired-get-file-for-visit)) ; use file or directory at point
                                      (directory-file-name (dired-current-directory)))) ; need to remove trailing slash for treemacs-find-file to work
                             (and (eq major-mode 'vterm-mode)
                                  (directory-file-name default-directory))))) ; need to remove trailing slash for treemacs-find-file to work
      
      (progn      ;; 1. Directly add the project path if Treemacs doesn't recognize it yet
        (unless (treemacs-is-path current-path :in-workspace)
          (message "%s not in treemacs workspace" current-path)
          
          (let* (;; Fallback safely: projectile -> project.el -> directory
                 (new-root (or (and (fboundp 'projectile-project-root)
                                    (projectile-project-root))
                               (and (fboundp 'project-current)
                                    (when-let ((pr (project-current)))
                                      (expand-file-name (project-root pr))))
                               (file-name-directory current-path)))
                 (project-name (my/treemacs-unique-project-name new-root)))
            (message "adding root:%s name:%s " new-root project-name)
            (treemacs-do-add-project-to-workspace new-root project-name)))
        
        ;; 2. Focus current-path in Treemacs
        (let* ((buffer-file-name current-path))
          (treemacs-find-file))
        
        ;; 3. Focus the active Treemacs window
        (treemacs-select-window))
    (user-error "Current buffer is not visiting a file")))

(define-minor-mode my/yaml-quick-fold-mode
  "Minor mode where TAB and f toggle folds without hijacking navigation."
  :lighter " [Fold]"
  :keymap (let ((map (make-sparse-keymap)))
            (define-key map (kbd "TAB") #'+fold/toggle)
            (define-key map (kbd "<tab>") #'+fold/toggle)
            (define-key map (kbd "f") #'+fold/toggle)
            (define-key map (kbd "C-g") (lambda () (interactive) (my/yaml-quick-fold-mode -1)))
            map))

;; useful cleaning up after trying out advices
;; (defun unadvise-all (symbol)
;;   "Remove all pieces of advice from SYMBOL."
;;   (interactive "fFunction: ")
;;   (advice-mapc (lambda (ad-fun _props)
;;                  (advice-remove symbol ad-fun))
;;                symbol))

(setq-default typescript-indent-level 2)

(setq vundo-glyph-alist vundo-ascii-symbols) ; unicode symbols cause misaligned branches


;; turn on GitHub flavored Markdown mode for .mdx files
;; also seesm to prevent ws-butler from causing problems with whitespace at the end of lines
(add-to-list 'auto-mode-alist '("\\.mdx\\'" . gfm-mode))


;; start in fullscreen
;; doom/reload will execute this and toggle it off
(toggle-frame-fullscreen)

(add-hook 'vue-mode-hook #'lsp!)


;; is auto-saving buffer changes to files a good idea?

;; (defun save-all ()
;;    (interactive)
;;    (save-some-buffers t))

;;  (add-hook 'focus-out-hook 'save-all)


;; white borders help between vterm panes that don't have a mode line
(custom-set-faces!
  '(vertical-border :foreground "white")
  '(window-divider :foreground "white"))


;; ===================== package customization =========================
;; https://github.com/doomemacs/core/blob/master/docs/getting_started.org#configuring-doom


;;https://github.com/jscheid/prettier.el#configuration
;;format on save where possible
                                        ;(add-hook 'after-init-hook #'global-prettier-mode)

;;causing a popup on save that says it can't find prettier
;; (use-package prettier
;;   :hook ((typescript-mode . prettier-mode)
;;          ;(js-mode . prettier-mode)
;;          (json-mode . prettier-mode)
;;          (yaml-mode . prettier-mode)
;;          (ruby-mode . prettier-mode)))

;; This was working, but it makes it difficult to see what expand-region is highlighting?
;; (use-package idle-highlight-mode
;;   :config (setq idle-highlight-idle-time 0.2 idle-highlight-visible-buffers t)

;;   :hook ((prog-mode text-mode) . idle-highlight-mode))

(use-package! casual
  :config
  (map! :map dired-mode-map "?" #'casual-dired-tmenu
        :map ibuffer-mode-map "?" #'casual-ibuffer-tmenu))



(provide 'my-config)
;;; my-config.el ends here
;;; 
