#!/bin/bash
# Web tier bootstrap:
#  1. installs Apache
#  2. downloads the website (index.html, images, GIFs) from the S3 bucket
#  3. forwards /app/ to the internal ALB (app tier)
dnf install -y httpd
systemctl enable httpd

# IMDSv2 metadata
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)

# Download the website (retry a few times in case IAM/S3 is still settling)
for i in 1 2 3 4 5; do
  aws s3 sync s3://${bucket_name} /var/www/html/ --region ${aws_region} && break
  sleep 10
done

# Fallback page if the download failed, so the ALB health check still passes
if [ ! -f /var/www/html/index.html ]; then
  echo "<h1>Web Tier - Sukhada Wagale</h1><p>$INSTANCE_ID in $AZ</p><p><a href='/app/'>App Tier</a></p>" > /var/www/html/index.html
fi

# Show which instance / AZ served the page
sed -i "s/__INSTANCE_ID__/$INSTANCE_ID/g; s/__AZ__/$AZ/g" /var/www/html/index.html

# Reverse proxy: /app/ -> internal ALB -> app tier
# (RewriteRule [P] resolves the ALB DNS name on every request, so ALB IP changes do not break it)
cat > /etc/httpd/conf.d/app-proxy.conf <<'PROXY'
RewriteEngine On
RewriteRule ^/app$ /app/ [R=301,L]
RewriteRule ^/app/(.*)$ http://${app_alb_dns}/$1 [P,L]
ProxyPassReverse "/app/" "http://${app_alb_dns}/"
PROXY

systemctl start httpd
