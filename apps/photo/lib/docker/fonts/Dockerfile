FROM public.ecr.aws/amazonlinux/amazonlinux:2023@sha256:9285a494aa14d4abba53a79af576ac2662b2a13a103beba224293707a8fd253d

RUN dnf install -y google-noto-sans-fonts \
  && dnf clean all \
  && mkdir -p /asset/fonts \
  && cp /usr/share/fonts/google-noto/NotoSans-Regular.ttf /asset/fonts/ \
  && cp /usr/share/fonts/google-noto/NotoSans-Bold.ttf /asset/fonts/

COPY fonts.conf /asset/fonts/
