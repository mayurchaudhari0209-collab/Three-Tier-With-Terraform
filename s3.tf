data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# Private bucket that stores the website (index.html + images/GIFs).
# Web instances download it at boot with `aws s3 sync`.
resource "aws_s3_bucket" "site" {
  bucket        = "${local.name_prefix}-site-${data.aws_caller_identity.current.account_id}"
  force_destroy = true

  tags = {
    Name = "${local.name_prefix}-site"
  }
}

resource "aws_s3_bucket_public_access_block" "site" {
  bucket                  = aws_s3_bucket.site.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

locals {
  content_types = {
    html = "text/html"
    png  = "image/png"
    gif  = "image/gif"
    css  = "text/css"
    js   = "application/javascript"
  }
}

# Uploads index.html and the images/GIFs that sit next to the .tf files
resource "aws_s3_object" "site" {
  for_each = fileset(path.module, "*.{html,png,gif}")

  bucket       = aws_s3_bucket.site.id
  key          = each.value
  source       = "${path.module}/${each.value}"
  etag         = filemd5("${path.module}/${each.value}")
  content_type = lookup(local.content_types, reverse(split(".", each.value))[0], "application/octet-stream")
}

# Allow the web instances (their IAM role) to read the bucket
resource "aws_iam_role_policy" "web_site_read" {
  name = "${local.name_prefix}-web-site-read"
  role = aws_iam_role.web.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = aws_s3_bucket.site.arn
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = "${aws_s3_bucket.site.arn}/*"
      }
    ]
  })
}
