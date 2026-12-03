#!/bin/sh

VERSION="$(git describe --tags)"
OS="$(uname|tr A-Z a-z)"
ARCH="$(uname -m)"

(
set -x
go build -o "files-md-server-${VERSION}/bin/files-md-server" ./cmd/server
cp -a web files-md-server-${VERSION}/web

trivy fs --format cyclonedx --output files-md-server-${VERSION}/sbom-cyclonedx.json .
trivy fs --format spdx-json --output files-md-server-${VERSION}/sbom-spdx.json .
trivy sbom --format json --output files-md-server-${VERSION}/trivy-security-report.json files-md-server-${VERSION}/sbom-cyclonedx.json

tar -cf - "files-md-server-${VERSION}"|xz -c9 >"files-md-server-${VERSION}-${OS}-${ARCH}.tar.xz"
github-sig.sh "files-md-server-${VERSION}-${OS}-${ARCH}.tar.xz"
virustotal-check.sh "files-md-server-${VERSION}-${OS}-${ARCH}.tar.xz"
)
rm -rf "files-md-server-${VERSION}"
