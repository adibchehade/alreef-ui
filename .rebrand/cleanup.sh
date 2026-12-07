#!/usr/bin/env bash
# Final touches after rebrand_full.sh
set -euo pipefail
cd "${1:?checkout}"
# third-party community tools keep their real names
grep -rlI --exclude-dir=.git --exclude-dir=.rebrand -e 'yukh975/3X-UI-Manager' -e 'nike38rus/3x-ui-exporter' . | xargs -r perl -pi -e '
  s#\[[^\]]*\]\(https://github.com/yukh975/3X-UI-Manager\)#[3X-UI Manager](https://github.com/yukh975/3X-UI-Manager)#g;
  s#\[[^\]]*\]\(https://github.com/nike38rus/3x-ui-exporter\)#[3x-ui-exporter](https://github.com/nike38rus/3x-ui-exporter)#g;'
# drop upstream donation buttons from READMEs
perl -0pi -e 's#\n<a href="https://www\.alreef\.es".*?</a>\n\n?</br>\n<a href="https://nowpayments\.io/donation/hsanaei".*?</a>\n##s' README*.md
# security contact
perl -0pi -e 's#ho3ein\.sanaei\@gmail\.com\. Automated reports from Anthropic.s OSS Scanner\nalso go to this address\.#adibchehade\@gmail.com.#' SECURITY.md
# go formatting after renames
if command -v gofmt >/dev/null; then gofmt -l . 2>/dev/null | xargs -r gofmt -w; fi
