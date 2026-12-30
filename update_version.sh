#!/bin/zsh
set -euo pipefail

cleanup() { rm -f tmp.swift(N) *.zip(N); }
trap cleanup EXIT

VERSION="26.11.0"

# Update ROOT_URL
ROOT_URL=""
if [[ "$VERSION" == 7* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73555000100900005862/com/sap/mobile/platform/client/hcp/sdk/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 6* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73554900100900005307/com/sap/mobile/platform/client/hcp/sdk/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 8* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73554900100900006843/com/sap/mobile/platform/client/hcp/sdk/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 9* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73555000100900006345/ios"
#ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73555000100900006345/com/sap/mobile/platform/client/hcp/sdk/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 10* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73554900100900008062/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 24.4* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73554900100900008403/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 24.8* || "$VERSION" == 24.12* || "$VERSION" == 25.4* || "$VERSION" == 25.8* || "$VERSION" == 25.11* || "$VERSION" == 26.1.* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73555000100900007915/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 26.4* || "$VERSION" == 26.8* || "$VERSION" == 26.11.* ]]; then
  ROOT_URL="https://rbsc.repositories.cloud.sap/nexus3/repository/maven73554900100900010451/ios"
  sed "s#let root.*#let root = \"$ROOT_URL\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
else
  echo "ERROR: unrecognised VERSION '$VERSION' — cannot determine ROOT_URL"
  exit 1
fi

# Update swift-tools-version
if [[ "$VERSION" == 9* ]]; then
  sed "s/.*swift-tools-version.*/\/\/ swift-tools-version:5.5/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 10* || "$VERSION" == 24.4* || "$VERSION" == 24.8* ]]; then
  sed "s/.*swift-tools-version.*/\/\/ swift-tools-version:5.9/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 24.12* || "$VERSION" == 25.4* || "$VERSION" == 25.8* || "$VERSION" == 25.11* || "$VERSION" == 26.1.* || "$VERSION" == 26.4* || "$VERSION" == 26.8* ]]; then
  sed "s/.*swift-tools-version.*/\/\/ swift-tools-version:6.0/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 26.11.* ]]; then
  sed "s/.*swift-tools-version.*/\/\/ swift-tools-version:6.2/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
else
  sed "s/.*swift-tools-version.*/\/\/ swift-tools-version:5.3/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
fi

# Update version
sed "s#let version.*#let version = \"$VERSION\"#" Package.swift > tmp.swift
mv tmp.swift Package.swift

# Update platforms
if [[ "$VERSION" == 7* || "$VERSION" == 8* ]]; then
  sed "s/.*platforms.*/    platforms: [.iOS(.v14)],/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 9* ]]; then
  sed "s/.*platforms.*/    platforms: [.iOS(.v15)],/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 10* || "$VERSION" == 24.4* || "$VERSION" == 24.8* ]]; then
  sed "s/.*platforms.*/    platforms: [.iOS(.v16)],/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 24.12* || "$VERSION" == 25.4* || "$VERSION" == 25.8* ]]; then
  sed "s/.*platforms.*/    platforms: [.iOS(.v17)],/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 25.11* || "$VERSION" == 26.1.* || "$VERSION" == 26.4* || "$VERSION" == 26.8* ]]; then
  sed "s/.*platforms.*/    platforms: [.iOS(.v18)],/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 26.11.* ]]; then
  sed "s/.*platforms.*/    platforms: [.iOS(.v26)],/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
elif [[ "$VERSION" == 6* ]]; then
  sed "s/.*platforms.*/    platforms: [.iOS(.v13)],/" Package.swift > tmp.swift
  mv tmp.swift Package.swift
else
  echo "ERROR: unrecognised VERSION '$VERSION' — cannot determine platforms"
  exit 1
fi

# Verify a downloaded zip against the Nexus .sha256 sidecar before trusting it.
# Aborts the script if the digests do not match.
verify_and_checksum() {
  local zipfile="$1"
  local url="$2"
  local expected
  expected=$(curl -n -L -f --silent --max-time 30 "${url}.sha256" | tr -d '[:space:]') || {
    echo "ERROR: could not fetch .sha256 sidecar for $zipfile — aborting" >&2
    rm -f "$zipfile"; exit 1
  }
  if [[ -z "$expected" || ${#expected} -ne 64 ]]; then
    echo "ERROR: invalid .sha256 sidecar for $zipfile (got: '$expected') — aborting" >&2
    rm -f "$zipfile"; exit 1
  fi
  local actual
  actual=$(swift package compute-checksum "$zipfile")
  if [[ "$actual" != "$expected" ]]; then
    echo "ERROR: checksum mismatch for $zipfile" >&2
    echo "  expected (Nexus sidecar): $expected" >&2
    echo "  actual   (local file):   $actual" >&2
    rm -f "$zipfile"; exit 1
  fi
  echo "$actual"
}

# Compute checksums
write_checksum() {
  local checksum="$1"
  local key="$2"
  if [[ -z "$checksum" || ${#checksum} -ne 64 ]]; then
    echo "ERROR: refusing to write empty or malformed checksum for $key — aborting" >&2
    exit 1
  fi
  sed "s#let ${key}.*#let ${key} = \"$checksum\"#" Package.swift > tmp.swift
  mv tmp.swift Package.swift
}

URL="$ROOT_URL/SAPCommon/$VERSION/SAPCommon-$VERSION-Release.xcframework.zip"
echo "Downloading: $URL"
curl -n -L -f "$URL" --output SAPCommon.zip
CHECKSUM=$(verify_and_checksum SAPCommon.zip "$URL")
write_checksum "$CHECKSUM" sapCommonChecksum

URL="$ROOT_URL/SAPFiori/$VERSION/SAPFiori-$VERSION-Release.xcframework.zip"
echo "Downloading: $URL"
curl -n -L -f "$URL" --output SAPFiori.zip
CHECKSUM=$(verify_and_checksum SAPFiori.zip "$URL")
write_checksum "$CHECKSUM" sapFioriChecksum

URL="$ROOT_URL/SAPFioriFlows/$VERSION/SAPFioriFlows-$VERSION-Release.xcframework.zip"
echo "Downloading: $URL"
curl -n -L -f "$URL" --output SAPFioriFlows.zip
CHECKSUM=$(verify_and_checksum SAPFioriFlows.zip "$URL")
write_checksum "$CHECKSUM" sapFioriFlowsChecksum

URL="$ROOT_URL/SAPFoundation/$VERSION/SAPFoundation-$VERSION-Release.xcframework.zip"
echo "Downloading: $URL"
curl -n -L -f "$URL" --output SAPFoundation.zip
CHECKSUM=$(verify_and_checksum SAPFoundation.zip "$URL")
write_checksum "$CHECKSUM" sapFoundationChecksum

URL="$ROOT_URL/SAPOData/$VERSION/SAPOData-$VERSION-Release.xcframework.zip"
echo "Downloading: $URL"
curl -n -L -f "$URL" --output SAPOData.zip
CHECKSUM=$(verify_and_checksum SAPOData.zip "$URL")
write_checksum "$CHECKSUM" sapODataChecksum

URL="$ROOT_URL/SAPOfflineOData/$VERSION/SAPOfflineOData-$VERSION-Release.xcframework.zip"
echo "Downloading: $URL"
curl -n -L -f "$URL" --output SAPOfflineOData.zip
CHECKSUM=$(verify_and_checksum SAPOfflineOData.zip "$URL")
write_checksum "$CHECKSUM" sapOfflineODataChecksum

URL="$ROOT_URL/SAPML/$VERSION/SAPML-$VERSION-Release.xcframework.zip"
echo "Downloading: $URL"
curl -n -L -f "$URL" --output SAPML.zip
CHECKSUM=$(verify_and_checksum SAPML.zip "$URL")
write_checksum "$CHECKSUM" sapMLChecksum
