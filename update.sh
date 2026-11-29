
#!/bin/bash

set -e

# Repository configuration
REPO="Chily's Repo"
VERSION="1.0"
CODENAME="stable"

# Directories
DEBS="./debs"
DIST="./dists/stable"
MAIN="$DIST/main"

echo "🌶️ Updating Chily's Repo..."

# Create directories
mkdir -p "$DEBS"

for ARCH in iphoneos-arm iphoneos-arm64; do
    mkdir -p "$MAIN/binary-$ARCH"

    echo "Generating Packages for $ARCH..."

    dpkg-scanpackages -m debs /dev/null \
        > "$MAIN/binary-$ARCH/Packages"

    gzip -kf "$MAIN/binary-$ARCH/Packages"
    bzip2 -kf "$MAIN/binary-$ARCH/Packages"
done

# Generate Release metadata
cat > "$DIST/Release" <<EOF
Origin: $REPO
Label: $REPO
Suite: stable
Version: $VERSION
Codename: $CODENAME
Architectures: iphoneos-arm iphoneos-arm64
Components: main
Description: La repo ufficiale di Chily per i tweak iOS!
EOF

# Generate checksums
cd "$DIST"

for HASH in MD5Sum SHA1 SHA256; do
    case "$HASH" in
        MD5Sum) COMMAND="md5sum" ;;
        SHA1) COMMAND="sha1sum" ;;
        SHA256) COMMAND="sha256sum" ;;
    esac

    echo "$HASH:" >> Release

    find main -type f \( \
        -name Packages -o \
        -name Packages.gz -o \
        -name Packages.bz2 \
    \) | sort | while read FILE; do
        SIZE=$(wc -c < "$FILE" | tr -d ' ')
        SUM=$($COMMAND "$FILE" | awk '{print $1}')
        echo " $SUM $SIZE $FILE" >> Release
    done
done

echo "🌶️ Chily's Repo updated successfully!"
