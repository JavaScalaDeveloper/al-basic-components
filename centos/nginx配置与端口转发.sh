# 安装 Nginx
#sudo dnf install -y nginx

# 创建配置：www → :3000，test → :3001
sudo tee /etc/nginx/conf.d/arelore.conf << 'EOF'
# 生产：www.arelore.com → 127.0.0.1:3000
server {
    listen 80;
    # listen 443 ssl;   # 有证书再打开，并配 ssl_certificate / ssl_certificate_key
    server_name www.arelore.com;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}

# 测试：test.arelore.com → 127.0.0.1:3001
server {
    listen 80;
    # listen 443 ssl;
    server_name test.arelore.com;

    location / {
        proxy_pass http://127.0.0.1:3001;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

# 检查并重载
sudo nginx -t && sudo systemctl reload nginx
# 首次安装可改用：
# sudo systemctl enable --now nginx
# 启动 Nginx
#sudo systemctl start nginx
#sudo systemctl enable nginx