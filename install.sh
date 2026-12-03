#!/usr/bin/env bash
# 組版に必要な Typst 0.14 系と Pandoc 3.x を、このリポジトリの bin/ に入れる。
# 既に条件を満たすものが PATH にあればそれを使い、入れ直さない。
# 対応：Linux / macOS（x86_64・arm64）。Windows は WSL で実行してください。
set -euo pipefail

TYPST_VERSION=0.14.2
PANDOC_VERSION=3.11

cd "$(dirname "$0")"
BIN="$PWD/bin"
mkdir -p "$BIN"
export PATH="$BIN:$PATH"

os=$(uname -s)
arch=$(uname -m)
case "$arch" in
  x86_64 | amd64) arch=x86_64 ;;
  aarch64 | arm64) arch=aarch64 ;;
  *) echo "未対応の CPU です: $arch" >&2; exit 1 ;;
esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

download() { curl -fsSL "$1" -o "$2"; }

# ---- Typst ----
if typst --version 2>/dev/null | grep -q '^typst 0\.14\.'; then
  echo "Typst: $(typst --version)（既存のものを使います）"
else
  case "$os" in
    Linux) target="$arch-unknown-linux-musl" ;;
    Darwin) target="$arch-apple-darwin" ;;
    *) echo "未対応の OS です: $os" >&2; exit 1 ;;
  esac
  echo "Typst $TYPST_VERSION を bin/ に入れます"
  download "https://github.com/typst/typst/releases/download/v$TYPST_VERSION/typst-$target.tar.xz" "$tmp/typst.tar.xz"
  tar -xJf "$tmp/typst.tar.xz" -C "$tmp"
  install -m 755 "$tmp/typst-$target/typst" "$BIN/typst"
  echo "Typst: $("$BIN/typst" --version)"
fi

# ---- Pandoc ----
if pandoc --version 2>/dev/null | head -1 | grep -q '^pandoc 3\.'; then
  echo "Pandoc: $(pandoc --version | head -1)（既存のものを使います）"
else
  case "$os/$arch" in
    Linux/x86_64) asset="pandoc-$PANDOC_VERSION-linux-amd64.tar.gz" ;;
    Linux/aarch64) asset="pandoc-$PANDOC_VERSION-linux-arm64.tar.gz" ;;
    Darwin/x86_64) asset="pandoc-$PANDOC_VERSION-x86_64-macOS.zip" ;;
    Darwin/aarch64) asset="pandoc-$PANDOC_VERSION-arm64-macOS.zip" ;;
  esac
  echo "Pandoc $PANDOC_VERSION を bin/ に入れます"
  download "https://github.com/jgm/pandoc/releases/download/$PANDOC_VERSION/$asset" "$tmp/$asset"
  case "$asset" in
    *.tar.gz) tar -xzf "$tmp/$asset" -C "$tmp" ;;
    *.zip) unzip -q "$tmp/$asset" -d "$tmp" ;;
  esac
  install -m 755 "$(find "$tmp" -type f -path '*/bin/pandoc' | head -1)" "$BIN/pandoc"
  echo "Pandoc: $("$BIN/pandoc" --version | head -1)"
fi

# ---- フォント ----
if command -v fc-list >/dev/null && ! fc-list : family | grep 'Noto Serif CJK JP' >/dev/null; then
  echo "注意: フォント Noto Serif CJK JP が見つかりません。インストールしてください。" >&2
fi

echo "準備ができました。bash compile.sh で組版できます。"
