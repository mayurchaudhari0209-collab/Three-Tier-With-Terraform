# Highly Available 3-Tier Architecture on AWS (Terraform)

Created by Sukhada Wagale

GitHub: https://github.com/sukhada30github
Repo: https://github.com/sukhada30github/3-Tier-Application-with-Terraform.git
LinkedIn: https://www.linkedin.com/in/sukhada-wagale-0961002b0/

```
Internet -> Public ALB -> Web tier (Apache ASG, public subnets)
                              |  /app/
                              v
                       Internal ALB -> App tier (ASG, private subnets, NAT)
                                           |  3306
                                           v
                                  RDS MySQL Multi-AZ (isolated DB subnets)
```

All files are in one folder (no sub-folders):

| File | What it does |
|------|--------------|
| provider.tf | Terraform + AWS provider |
| variables.tf | All variables |
| vpc.tf | VPC and Availability Zones |
| igw.tf | Internet gateway + public route table |
| subnets.tf | Public (web), private app and private DB subnets |
| nat_gateway.tf | One NAT gateway per AZ |
| route_private.tf | Private route tables (app via NAT, DB isolated) |
| alb_sg.tf | Security groups for the public ALB and the internal ALB |
| web_sg.tf / app_sg.tf / db_sg.tf | Security groups for each tier |
| ec2.tf | IAM roles + launch templates (web and app) |
| auto-scaling-group.tf | Web and app Auto Scaling Groups + scaling policies |
| alb.tf | Public ALB (web) and internal ALB (app) |
| rds.tf | RDS MySQL Multi-AZ |
| s3.tf | Private S3 bucket that holds the website files |
| install-apache.sh / install-app.sh | Boot scripts for web and app instances |
| index.html + *.png + *.gif | The web page (Terraform info image, Terraform vs Ansible, HCL GIF) |
| outputs.tf, terraform.tfvars | Outputs and your values |

## Deploy

```bash
terraform init
terraform plan
terraform apply
```

Open the `website_url` output in your browser (wait 3-5 minutes for health checks).
To change the page, edit `index.html` or the images and run `terraform apply` again.

## Cost warning

NAT gateways (2), two ALBs and a Multi-AZ RDS instance cost money while running.
Set `db_multi_az = false` in `terraform.tfvars` to save cost, and clean up with:

```bash
terraform destroy
```
