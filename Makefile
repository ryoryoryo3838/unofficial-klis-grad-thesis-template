# KLIS 卒業論文（非公式テンプレート）ビルド
PANDOC ?= pandoc
TYPST  ?= typst
BUILD  ?= build

CHAPTERS := $(sort $(wildcard chapters/*.md))
KLIS     := $(wildcard klis/*)
PANDOC_OPTS := --metadata-file=metadata.yaml -t typst --standalone

.PHONY: all thesis abstract count typ examples clean
all: thesis abstract count

thesis: $(BUILD)/thesis.pdf
abstract: $(BUILD)/abstract.pdf

# 中間 .typ をプロジェクト直下扱い（stdin）で渡すので、図や .bib のパスはプロジェクトルート基準で書ける
$(BUILD)/thesis.pdf: metadata.yaml $(CHAPTERS) $(KLIS) $(wildcard *.bib) $(wildcard figures/*)
	@mkdir -p $(BUILD)
	$(PANDOC) $(PANDOC_OPTS) --template=klis/thesis.typ --lua-filter=klis/crossref.lua --lua-filter=klis/citeyear.lua --lua-filter=klis/endnotes.lua $(CHAPTERS) \
	  | $(TYPST) compile --root . - $@

$(BUILD)/abstract.pdf: metadata.yaml abstract.md $(KLIS)
	@mkdir -p $(BUILD)
	$(PANDOC) $(PANDOC_OPTS) --template=klis/abstract.typ abstract.md \
	  | $(TYPST) compile --root . - $@

# 本文の分量（書式：12,000 字以上／英文 4,000 語以上）
count:
	@$(PANDOC) --metadata-file=metadata.yaml --lua-filter=klis/count.lua -t plain -o /dev/null $(CHAPTERS)

# デバッグ用：Pandoc が生成した Typst ソースを確認する
typ:
	@mkdir -p $(BUILD)
	$(PANDOC) $(PANDOC_OPTS) --template=klis/thesis.typ --lua-filter=klis/crossref.lua --lua-filter=klis/citeyear.lua --lua-filter=klis/endnotes.lua $(CHAPTERS) -o $(BUILD)/thesis.typ

# README 用の組版例（examples/）を作り直す（pdftoppm が必要）
examples: thesis abstract
	@mkdir -p examples
	cp $(BUILD)/thesis.pdf $(BUILD)/abstract.pdf examples/
	rm -f examples/*.png
	pdftoppm -r 60 -png examples/thesis.pdf examples/thesis
	pdftoppm -r 60 -png examples/abstract.pdf examples/abstract

clean:
	rm -rf $(BUILD)
