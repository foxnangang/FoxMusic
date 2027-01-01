# FoxMusic CLI 下载器容器（Linux x64 单文件；glibc 产物跑在 alpine + gcompat 上）
# 构建：把 dist/foxmusic_cli（Linux 产物）与本 Dockerfile 放同一目录
#   docker build -t foxmusic-cli -f docker/Dockerfile .
# 用法：
#   docker run --rm -v "$PWD/music:/downloads" foxmusic-cli -n 3 -o /downloads 周杰伦 晴天
#   docker run --rm foxmusic-cli -s 周杰伦 晴天          # 只搜索
FROM alpine:3.21
RUN apk add --no-cache gcompat
COPY foxmusic_cli /usr/local/bin/foxmusic
RUN chmod +x /usr/local/bin/foxmusic && mkdir -p /downloads
WORKDIR /downloads
ENTRYPOINT ["foxmusic"]
CMD ["--help"]
