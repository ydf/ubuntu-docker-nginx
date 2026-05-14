FROM ubuntu:latest AS builder
RUN apt-get update && apt-get install -y \
    build-essential \
    libpcre2-dev \
    zlib1g-dev \
    libssl-dev \
    git \
    wget

RUN sed -Ei 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/ubuntu.sources
RUN apt update && apt source nginx
# 克隆模块仓库
RUN git clone https://github.com/simon987/ngx_http_js_challenge_module.git /tmp/ngx_http_js_challenge_module

# 构建动态模块
RUN cd /nginx-* && \
    ./configure --with-compat --add-dynamic-module=/tmp/ngx_http_js_challenge_module && \
    make modules

# 第二阶段：运行时镜像
FROM ubuntu:latest

RUN apt-get update && apt-get install -y nginx libnginx-mod-http-geoip2

# 从构建阶段复制模块文件
COPY --from=builder /nginx-*/objs/ngx_http_js_challenge_module.so /usr/lib/nginx/modules/

# 配置 Nginx 加载模块
RUN echo "load_module modules/ngx_http_js_challenge_module.so;" > /etc/nginx/modules-enabled/ngx_http_js_challenge_module.conf

# 暴露端口
EXPOSE 80

# 启动 Nginx
CMD ["nginx", "-g", "daemon off;"]
