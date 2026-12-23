FROM alpine:3.25 AS build

ARG VERSION=0.173.0

ADD https://github.com/gohugoio/hugo/releases/download/v${VERSION}/hugo_${VERSION}_linux-amd64.tar.gz /hugo.tar.gz
RUN tar -zxvf hugo.tar.gz

RUN apk add --no-cache chromium poppler-utils

COPY . /site
WORKDIR /site

RUN /hugo --minify --panicOnWarning

# chromium exits 0 on a missing page or a failed write, and hugo has already copied the committed cv.pdf to public.
# the checks: not empty, 2 pages, all three fonts embedded, the screen-only download button not printed
RUN rm -f public/cv.pdf \
    && chromium --headless --no-sandbox --disable-gpu --no-pdf-header-footer --virtual-time-budget=5000 \
        --print-to-pdf=public/cv.pdf file:///site/public/index.html \
    && test -s public/cv.pdf \
    && pdfinfo public/cv.pdf | grep -qx 'Pages: *2' \
    && pdffonts public/cv.pdf | grep -q IBMPlexSans-Regular \
    && pdffonts public/cv.pdf | grep -q IBMPlexSans-Italic \
    && pdffonts public/cv.pdf | grep -q Bricolage \
    && ! pdftotext public/cv.pdf - | grep -q 'Download PDF'

FROM nginx:1.30-alpine

WORKDIR /usr/share/nginx/html/

RUN rm -fr * .??*

COPY _docker/ /etc/nginx/conf.d/

RUN chmod 0644 /etc/nginx/conf.d/expires.inc
RUN chmod 0644 /etc/nginx/conf.d/default.conf

COPY --from=build /site/public /usr/share/nginx/html
