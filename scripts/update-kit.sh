#!/usr/bin/env bash
# Copies the official tests of DMN, the "Technology Compatibility Kit", into the folder tck/.
# The test classes of the package DMN-Tests read them there and make one test of each case.
#
#   scripts/update-kit.sh            copies the version that is named below
#   scripts/update-kit.sh <folder>   copies from a clone that you have
set -euo pipefail

repository=https://github.com/dmn-tck/tck
commit=83608b156ec261462f55d9826ea11bc44f3d9c7d

cd "$(dirname "$0")/.."
clone=${1:-}
if [ -z "$clone" ]; then
	clone=$(mktemp -d)
	trap 'rm -rf "$clone"' EXIT
	git -C "$clone" init --quiet
	git -C "$clone" fetch --quiet --depth 1 "$repository" "$commit"
	git -C "$clone" checkout --quiet FETCH_HEAD
fi
found=$(git -C "$clone" rev-parse HEAD)
if [ "$found" != "$commit" ]; then
	echo "The clone is at $found, and not at $commit" >&2
	exit 1
fi

rm -rf tck
mkdir tck
cp "$clone"/LICENSE-ASL-2.0.txt tck/LICENSE
(
	cd "$clone/TestCases"
	find compliance-level-2 compliance-level-3 non-compliant \( -name '*.dmn' -o -name '*.xml' \) -print0 |
		while IFS= read -r -d '' file; do
			mkdir -p "$OLDPWD/tck/$(dirname "$file")"
			cp "$file" "$OLDPWD/tck/$file"
		done
)

cat > tck/README.md <<END
# Official tests of DMN

These files are a copy of the folder \`TestCases\` of the
[Technology Compatibility Kit for DMN]($repository),
at the commit [$commit]($repository/tree/$commit/TestCases).
Their licence is Apache-2.0, see [LICENSE](LICENSE).

Do not change a file here. The script \`scripts/update-kit.sh\` writes this folder.
END
