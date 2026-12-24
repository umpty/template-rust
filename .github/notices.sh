#!/usr/bin/env bash
set -euo pipefail

texts() {
  find "$1" -maxdepth 1 -type f 2> /dev/null | grep -iE '/(licen[cs]e|copying|notice|unlicense|copyright)[^/]*$' | sort || true
}

if ! cargo metadata --locked --no-deps --format-version 1 | jq -e 'any(.packages[].targets[]; .kind | index("bin"))' > /dev/null; then
  exit 0
fi

targets=()
for target in {x86_64,aarch64}-{unknown-linux-gnu,unknown-linux-musl,apple-darwin,pc-windows-msvc}; do
  targets+=(--target "$target")
done

missing=0
crates=$(cargo tree --workspace --locked --edges normal,no-proc-macro "${targets[@]}" --prefix none --format '{p}' | tr -d '\r' | awk 'NF { print $1 "@" substr($2, 2) }' | sort -u)
{
  while IFS='|' read -r id license directory file; do
    if ! grep -qxF "$id" <<< "$crates"; then
      continue
    fi
    found=$(texts "$directory")
    if [ -n "$file" ] && [ -f "$directory/$file" ]; then
      found=$(printf '%s\n%s\n' "$found" "$directory/$file" | sort -u)
    fi
    if [ -z "$found" ] && [ -f ".github/notices/${id%@*}.txt" ]; then
      found=.github/notices/${id%@*}.txt
    fi
    if [ -z "$found" ]; then
      echo "$id ($license) has no license text. Put it in .github/notices/${id%@*}.txt" >&2
      missing=1
      continue
    fi
    printf '%s (%s)\n\n' "$id" "$license"
    while IFS= read -r text; do
      if [ -n "$text" ]; then
        tr -d '\r' < "$text"
        echo
      fi
    done <<< "$found"
    printf '%s\n\n' ----------------------------------------
  done < <(cargo metadata --locked --all-features --format-version 1 |
    jq -r '.packages[] | select(.source) | [.name + "@" + .version, .license // "see below", (.manifest_path | gsub("\\\\"; "/") | rtrimstr("/Cargo.toml")), .license_file // ""] | join("|")' | tr -d '\r' | sort)
  echo "Rust standard library $(rustc --version | awk '{ print $2 }') (Apache-2.0 OR MIT)"
  perl -0pe 's/<(style|script).*?<\/\1>//gs; s/<[^>]*>//g; s/&lt;/</g; s/&gt;/>/g; s/&quot;/"/g; s/&#39;/\x27/g; s/&amp;/&/g; s/[ \t\r]+\n/\n/g; s/\n{3,}/\n\n/g' \
    "$(rustc --print sysroot)/share/doc/rust/COPYRIGHT-library.html"
} > NOTICES
exit "$missing"
