# bsicons (development version)

* Update icon update script to automatically fetch the latest release and refresh icon data.
* Update icons from v1.11.1 to v1.13.1 (see [release notes](https://github.com/twbs/icons/releases/tag/v1.13.1)). (#17)
* `bs_icon()` now renders decorative icons with `aria-hidden="true"` and `focusable="false"` instead of combining `aria-hidden="true"` with `role="img"`. Empty and whitespace-only titles are now treated as decorative when `a11y = "auto"`. (@shelbylevel, #20)

# bsicons 0.1.2

* Update icons from v1.10.2 to v1.11.1 (see [release notes](https://github.com/twbs/icons/releases/tag/v1.11.1)). (#9)
* `bs_icon()` now defaults to `a11y="sem"` when `title` is provided, meaning that the title is shown on hover and announced by screen readers by default (#8).

# bsicons 0.1.1

* Improved default vertical alignment of icons in an inline context (#4).
* Improved error message when an unrecognized icon is provided to `bs_icon()` (#5). 

# bsicons 0.1

* Initial release of package.
