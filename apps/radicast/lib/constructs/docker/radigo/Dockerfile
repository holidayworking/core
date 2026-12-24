FROM mwader/static-ffmpeg:9.0.2-1@sha256:f5d100184884eb3e82b0eb14bb5ebf98da99826ac824989720297fb9ef21c822 AS ffmpeg

FROM golang:1.27.5-trixie@sha256:0927a69e8e51ee2a7c8a9eebd81faf0dc9b363f3192a7e84f8c9b41635565f3c

COPY --from=ffmpeg /ffmpeg /asset/bin/ffmpeg
COPY --from=ffmpeg /ffprobe /asset/bin/ffprobe

ADD https://github.com/yfujikaw/radigo.git#bb1a26850bbf4d4a7809d35b2f4a97cf77611d08 /tmp/radigo

# Drop the preroll: it fills every 15s window, so nothing else gets recorded.
RUN cd /tmp/radigo \
  && grep -q '"preroll"' timeshift_compat.go \
  && sed -i '/"preroll"/d' timeshift_compat.go \
  && CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -o /asset/bin/radigo ./cmd/radigo
