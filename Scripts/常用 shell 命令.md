# 常用 Shell 命令

以下命令以 Linux 环境为例。执行前请根据实际主机名、端口和路径替换示例值。

## 文本处理

### 统计重复行及出现次数

先排序，再合并连续的相同行。可以使用管道继续筛选出现次数最多的结果：

```shell
sort app.log | uniq -c | sort -nr
```

只查看前 10 个重复项：

```shell
sort app.log | uniq -c | sort -nr | head -10
```

## 网络连接

### 查看 TCP 端口连接数

统计到本机 80 端口的 TCP 连接数：

```shell
ss -nt state established '( dport = :80 )' | tail -n +2 | wc -l
```

统计到本机各端口的 ESTABLISHED 连接数：

```shell
ss -Hnt state established | awk '{print $4}' | awk -F '[: ]' '{print $NF}' | sort | uniq -c | sort -nr
```

> 旧版系统可使用 `netstat -nt | grep ':80 '`，部分系统的输出格式可能不同。

### 查看监听端口

查看所有正在监听的 TCP 端口及对应进程：

```shell
ss -lntp
```

查看指定端口是否被占用：

```shell
ss -lntp 'sport = :8080'
lsof -iTCP:8080 -sTCP:LISTEN
```

### 按本地地址或端口筛选连接

以下示例中的地址和端口请替换为实际值：

```shell
ss -ntp src 192.168.119.103:80
ss -ntp dst 192.168.119.113:443
```

查看所有到达指定远端地址的连接：

```shell
ss -ntp dst 192.168.119.113
```

### 批量查看监听进程及端口

适用于需要快速定位监听端口对应进程的场景：

```bash
#!/bin/bash

ss -lntp | awk 'NR > 1 {print $NF}' \
  | sed -n 's/.*pid=\([0-9]\+\).*/\1/p' \
  | sort -nu |
while read -r pid; do
    echo
    ps -fp "$pid"
    ss -lntp | grep "pid=$pid,"
done
```

## 文件传输

### 同步远程目录

使用 SSH 自定义端口同步远程目录：

```shell
rsync -avzP --progress \
  -e "ssh -p 2222" \
  devuser@192.0.2.10:/srv/template/ \
  /data/template/
```

- 源路径末尾的 `/` 表示同步目录内容，不包含目录本身。
- 目标路径末尾的 `/` 表示同步到该目录下。
- 同步前建议先使用 `--dry-run` 检查将要执行的变更：

```shell
rsync -avzP --dry-run \
  -e "ssh -p 2222" \
  devuser@192.0.2.10:/srv/template/ \
  /data/template/
```

## 进程管理

### 查看 CPU 占用最高的进程

查看占用 CPU 前 10 的进程：

```shell
ps -eo pid,pcpu,pmem,user,stat,comm --sort=-pcpu | head -11
```

查看占用内存最高的进程：

```shell
ps -eo pid,pcpu,pmem,user,stat,comm --sort=-pmem | head -11
```

