FROM public.ecr.aws/amazonlinux/amazonlinux:2023@sha256:9e9af0f7601231ecd771b27e649d6a6e857f3b527d269950c648cc5eaf4cfa1f

RUN dnf install -y google-noto-sans-fonts \
  && dnf clean all \
  && mkdir -p /asset/fonts \
  && cp /usr/share/fonts/google-noto/NotoSans-Regular.ttf /asset/fonts/ \
  && cp /usr/share/fonts/google-noto/NotoSans-Bold.ttf /asset/fonts/

COPY fonts.conf /asset/fonts/
