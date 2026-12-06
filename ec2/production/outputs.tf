output "nodes" {
  description = "Node inventory for DNS, monitoring, and deployment workflows."
  value = {
    for name, node in aws_instance.node : name => {
      id         = node.id
      private_ip = node.private_ip
      subnet_id  = node.subnet_id
      role       = var.nodes[name].role
      az         = node.availability_zone
    }
  }
}
