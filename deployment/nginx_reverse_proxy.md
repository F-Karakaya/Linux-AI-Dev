# NGINX Reverse Proxy Configuration

Directly exposing Uvicorn/Gunicorn to the public internet is not recommended. NGINX should be used as a reverse proxy to handle SSL termination, buffering, and load balancing.

## Configuration

Create `/etc/nginx/sites-available/ai-inference`:

```nginx
server {
    listen 80;
    server_name ai-api.example.com;

    # For SSL (Recommended)
    # listen 443 ssl;
    # ssl_certificate /etc/letsencrypt/live/ai-api.example.com/fullchain.pem;
    # ssl_certificate_key /etc/letsencrypt/live/ai-api.example.com/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # Timeouts for long-running inference requests
        proxy_read_timeout 60s;
        proxy_connect_timeout 60s;
    }

    # Health check endpoint
    location /health {
        proxy_pass http://127.0.0.1:8000/health;
        access_log off; # Reduce noise in logs
    }
}
```

## Activation

1. Link the configuration:
   ```bash
   sudo ln -s /etc/nginx/sites-available/ai-inference /etc/nginx/sites-enabled/
   ```
2. Test configuration:
   ```bash
   sudo nginx -t
   ```
3. Reload NGINX:
   ```bash
   sudo systemctl reload nginx
   ```
