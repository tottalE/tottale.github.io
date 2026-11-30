#!/bin/bash
# Double-click in Finder: builds the wiki into public/
cd "$(dirname "$0")"
bash build.sh
echo
echo "Done. You can close this window."
