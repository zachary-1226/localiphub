# 使用轻量级 Go 官方镜像，适配当前 Go 技术栈
FROM golang:1.24-alpine

# 设定容器内统一工作目录
WORKDIR /app

# 安装系统依赖：git 用于依赖拉取及保留仓库历史相关操作，ca-certificates 用于 HTTPS 访问
RUN apk add --no-cache git ca-certificates tzdata

# 先复制 go mod 文件以利用构建缓存，加速依赖下载
COPY go.mod go.sum ./

# 下载 Go 依赖
RUN go mod download

# 复制项目全部内容到 /app（包含隐藏文件，如 .git）
COPY . .

# 预编译生成可执行文件，减少容器启动时编译开销
RUN go build -o /usr/local/bin/localiphub ./ip_service_main.go

# 默认服务端口
EXPOSE 8000

# 默认端口环境变量，可在 docker run 时覆盖
ENV HTTP_PORT=8000

# 启动核心服务（代码中已绑定 0.0.0.0）
CMD ["/usr/local/bin/localiphub"]
