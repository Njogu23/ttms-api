# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding database..."

# Agency 1 — Demo Travel Co (active)
demo_agency = Agency.find_or_create_by!(subdomain: "demo") do |a|
  a.name = "Demo Travel Co"
  a.status = "active"
  a.trial_ends_at = nil
end

# Agency 2 — Sunset Tours (trial)
sunset_agency = Agency.find_or_create_by!(subdomain: "sunset") do |a|
  a.name = "Sunset Tours"
  a.status = "trial"
  a.trial_ends_at = 14.days.from_now
end

# Demo agency users
User.find_or_create_by!(email: "admin@demo.com", agency: demo_agency) do |u|
  u.first_name = "Alice"
  u.last_name  = "Admin"
  u.password   = "password123"
  u.password_confirmation = "password123"
  u.role       = "admin"
  u.active     = true
end

User.find_or_create_by!(email: "agent@demo.com", agency: demo_agency) do |u|
  u.first_name = "Bob"
  u.last_name  = "Agent"
  u.password   = "password123"
  u.password_confirmation = "password123"
  u.role       = "agent"
  u.active     = true
end

User.find_or_create_by!(email: "ops@demo.com", agency: demo_agency) do |u|
  u.first_name = "Carol"
  u.last_name  = "Operations"
  u.password   = "password123"
  u.password_confirmation = "password123"
  u.role       = "operations"
  u.active     = true
end

User.find_or_create_by!(email: "finance@demo.com", agency: demo_agency) do |u|
  u.first_name = "Dave"
  u.last_name  = "Finance"
  u.password   = "password123"
  u.password_confirmation = "password123"
  u.role       = "finance"
  u.active     = true
end

# Sunset agency users
User.find_or_create_by!(email: "admin@sunset.com", agency: sunset_agency) do |u|
  u.first_name = "Eve"
  u.last_name  = "Admin"
  u.password   = "password123"
  u.password_confirmation = "password123"
  u.role       = "admin"
  u.active     = true
end

User.find_or_create_by!(email: "agent@sunset.com", agency: sunset_agency) do |u|
  u.first_name = "Frank"
  u.last_name  = "Agent"
  u.password   = "password123"
  u.password_confirmation = "password123"
  u.role       = "agent"
  u.active     = true
end

puts "Done! Seeded #{Agency.count} agencies and #{User.count} users."
puts ""
puts "Demo agency (subdomain: demo):"
puts "  admin@demo.com     / password123  [admin]"
puts "  agent@demo.com     / password123  [agent]"
puts "  ops@demo.com       / password123  [operations]"
puts "  finance@demo.com   / password123  [finance]"
puts ""
puts "Sunset agency (subdomain: sunset):"
puts "  admin@sunset.com   / password123  [admin]"
puts "  agent@sunset.com   / password123  [agent]"
