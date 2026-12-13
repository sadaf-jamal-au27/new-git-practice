output "instance_name" {
  description = "Name of the instance."
  value       = google_compute_instance.this.name
}

output "instance_self_link" {
  description = "Self link of the instance."
  value       = google_compute_instance.this.self_link
}

output "internal_ip" {
  description = "Internal IP address assigned to the instance."
  value       = google_compute_instance.this.network_interface[0].network_ip
}
