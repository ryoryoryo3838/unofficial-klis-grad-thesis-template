pandoc \
    src/1はじめに.md \
    src/2本論.md \
    src/3おわりに.md \
    -o "output/paper.pdf" \
    --pdf-engine=typst \
    --metadata-file=author.json \
    --template=template.typ 
