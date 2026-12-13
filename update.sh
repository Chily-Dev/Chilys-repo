
#!/bin/bash
set -e
mkdir -p debs
dpkg-scanpackages -m debs /dev/null > Packages
gzip -kf Packages
bzip2 -kf Packages
touch .nojekyll
echo "Repo aggiornata 🌶️"
