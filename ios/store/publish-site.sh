#!/bin/bash
# Puts the help and privacy pages online at https://joedo29.github.io/hello-pip
# Run it yourself: it asks for the public contact email, which is never saved in this repository.
set -eo pipefail
here=$(cd "$(dirname "$0")" && pwd); repo=joedo29/hello-pip; site=https://joedo29.github.io/hello-pip
read -rp "Public contact email for the pages: " contact
[[ $contact =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]] || { echo "That doesn't look like an email address. Nothing was published."; exit 1; }
work=$(mktemp -d); cp "$here"/site/* "$work"; cd "$work"; touch .nojekyll
sed -i '' "s/CONTACT_EMAIL/$contact/g" index.html privacy.html
[ -n "$DRY_RUN" ] && { grep -c "mailto:$contact" index.html privacy.html; echo "Dry run: nothing was published."; exit 0; }
git init -qb main; git add -A
git -c user.name=joedo29 -c user.email=joedo29@users.noreply.github.com commit -qm "Hello Pip help and privacy pages"
gh repo view $repo >/dev/null 2>&1 || gh repo create $repo --public --description "Help and privacy pages for the Hello Pip app"
gh auth setup-git; git push -qf "https://github.com/$repo.git" main
gh api repos/$repo/pages >/dev/null 2>&1 || gh api -X POST repos/$repo/pages -f 'source[branch]=main' -f 'source[path]=/' >/dev/null
echo "Sent. Waiting for the pages to appear (about a minute)..."
for _ in $(seq 36); do curl -sf "$site/privacy.html" >/dev/null && { echo "Live: $site"; exit 0; }; sleep 5; done
echo "Not live yet. Try $site/privacy.html again in a few minutes."
