#!/bin/zsh
set -euo pipefail

script_dir=${0:A:h}
project_dir=${script_dir:h}
configuration=${1:-debug}

case "$configuration" in
  debug|release) ;;
  *)
    echo "Usage: $0 [debug|release]" >&2
    exit 2
    ;;
esac

cd "$project_dir"
swift build -c "$configuration" --product DiffLangWorkbench

binary_dir=$(swift build -c "$configuration" --show-bin-path)
executable_path="$binary_dir/DiffLangWorkbench"
resource_bundle_path="$binary_dir/DiffLangSwift_DiffLangAuthoringViews.bundle"
app_root="$project_dir/.build/app"
app_path="$app_root/DiffLangWorkbench.app"
contents_path="$app_path/Contents"

if [[ ! -x "$executable_path" ]]; then
  echo "Missing executable: $executable_path" >&2
  exit 1
fi

if [[ ! -d "$resource_bundle_path" ]]; then
  echo "Missing resource bundle: $resource_bundle_path" >&2
  exit 1
fi

if [[ "$app_path" != "$project_dir/.build/app/DiffLangWorkbench.app" ]]; then
  echo "Refusing to replace unexpected app path: $app_path" >&2
  exit 1
fi

rm -rf "$app_path"
mkdir -p "$contents_path/MacOS" "$contents_path/Resources"

ditto "$executable_path" "$contents_path/MacOS/DiffLangWorkbench"
ditto "$project_dir/App/Info.plist" "$contents_path/Info.plist"
ditto \
  "$resource_bundle_path" \
  "$contents_path/Resources/DiffLangSwift_DiffLangAuthoringViews.bundle"

codesign --force --deep --sign - "$app_path" >/dev/null
echo "$app_path"
