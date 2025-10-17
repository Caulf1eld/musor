server {
    listen 80;
    server_name web3live.ru www.web3live.ru;

    root /var/www/web3live.ru;
    index index.html;

    access_log /var/log/nginx/web3live_access.log;
    error_log  /var/log/nginx/web3live_error.log;

    # 1) Статика фронта
    location / {
        try_files $uri $uri/ /index.html;
    }

    # 2) Картинки (и другие файлы), которые кладёт админка
    location /uploads/ {
        alias /opt/web3live-api/uploads/;
        autoindex off;
        access_log off;
        add_header Cache-Control "public, max-age=31536000, immutable";
        try_files $uri =404;
    }

    # 3) API бэка (если фронт ходит на /api/...)
    location /api/ {
        proxy_pass http://127.0.0.1:8000/api/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }

    # 4) Прямой доступ к JSON (если фронт читает файлы, а не API)
    #    /config.json
    location = /config.json {
        alias /opt/web3live-api/config.json;
        default_type application/json;
        add_header Cache-Control "no-store";
    }

    #    /posts/*.json  (подстрой, если у тебя другая структура)
    location /posts/ {
        alias /opt/web3live-api/posts/;
        default_type application/json;
        autoindex off;
        try_files $uri =404;
        add_header Cache-Control "no-store";
    }
}
