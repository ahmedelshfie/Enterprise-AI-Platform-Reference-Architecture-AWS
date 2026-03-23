package terraform.plan

resource_is_relevant(rc) {
  rc.mode == "managed"
  rc.change.after != null
  not startswith(rc.type, "null_")
  not startswith(rc.type, "random_")
}

has_non_empty_tag(tags, key) {
  tags[key]
  tags[key] != ""
}

deny[msg] {
  rc := input.resource_changes[_]
  resource_is_relevant(rc)
  after := rc.change.after
  after.tags
  required := data.required_tags[_]
  not has_non_empty_tag(after.tags, required)
  msg := sprintf("%s is missing required tag %q", [rc.address, required])
}
