package terraform.plan

allowed_region(region) {
  data.allowed_regions[_] == region
}

deny[msg] {
  rc := input.resource_changes[_]
  rc.mode == "managed"
  after := rc.change.after
  after != null
  after.region
  not allowed_region(after.region)
  msg := sprintf("%s targets region %q which is not in governance/standards.yaml allowed_regions", [rc.address, after.region])
}
