package terraform.plan

is_world_open(cidr) {
  cidr == "0.0.0.0/0"
}

deny[msg] {
  rc := input.resource_changes[_]
  rc.type == "aws_security_group_rule"
  lower(rc.change.after.type) == "ingress"
  port := rc.change.after.from_port
  port == 22
  cidr := rc.change.after.cidr_blocks[_]
  is_world_open(cidr)
  msg := sprintf("%s allows SSH from the internet", [rc.address])
}

deny[msg] {
  rc := input.resource_changes[_]
  rc.type == "aws_security_group_rule"
  lower(rc.change.after.type) == "ingress"
  port := rc.change.after.from_port
  port == 3389
  cidr := rc.change.after.cidr_blocks[_]
  is_world_open(cidr)
  msg := sprintf("%s allows RDP from the internet", [rc.address])
}

deny[msg] {
  rc := input.resource_changes[_]
  rc.type == "aws_s3_bucket_acl"
  acl := lower(rc.change.after.acl)
  acl == "public-read"
  msg := sprintf("%s sets S3 ACL %q which is not allowed", [rc.address, rc.change.after.acl])
}

deny[msg] {
  rc := input.resource_changes[_]
  rc.type == "aws_s3_bucket_acl"
  acl := lower(rc.change.after.acl)
  acl == "public-read-write"
  msg := sprintf("%s sets S3 ACL %q which is not allowed", [rc.address, rc.change.after.acl])
}