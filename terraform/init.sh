#!/bin/bash
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
STATE=cloud-foir-sss-$ACCOUNT-tfstate
aws s3api create-bucket --bucket $STATE --region eu-north-1 --create-bucket-configuration LocationConstraint=eu-north-1
aws s3api put-bucket-versioning --bucket $STATE --versioning-configuration Status=Enabled
echo $STATE
