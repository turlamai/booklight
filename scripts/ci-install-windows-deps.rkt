#lang racket/base
;; GitHub-hosted Windows Racket 9.3 sometimes fails while enumerating its
;; win32-store ROOT certificates (X509*->C receives #f). Use the CA bundle
;; bundled with the runner's Node.js Mozilla roots, without disabling TLS/hostname validation.
;; This must run in the SAME Racket process as the package downloads.
(require openssl
         pkg
         racket/file)

(define bundle (getenv "BOOKLIGHT_CI_CA_BUNDLE"))
(unless (and bundle
             (file-exists? bundle)
             (regexp-match? #rx#"-----BEGIN CERTIFICATE-----"
                            (file->bytes bundle)))
  (error 'ci-install-windows-deps
         "trusted Mozilla PEM CA bundle is missing or invalid"))

(ssl-default-verify-sources (list bundle))

;; All production dependencies are resolved from the pinned Glaze package.
(define glaze-pin (getenv "GLAZE_PIN"))
(unless (and glaze-pin (regexp-match? #px"^[0-9a-f]{40}$" glaze-pin))
  (error 'ci-install-windows-deps "GLAZE_PIN must be an immutable commit SHA"))
(pkg-install-command #:auto #t #:no-docs #t
                     (format "https://github.com/turlamai/glaze.git#~a" glaze-pin))
