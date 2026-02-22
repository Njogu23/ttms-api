# app/blueprints/agency_blueprint.rb
class AgencyBlueprint < BaseBlueprint
  # Default view — safe public fields
  fields :id, :name, :subdomain, :status

  field :trial_ends_at do |agency|
    agency.trial_ends_at&.strftime("%Y-%m-%d")
  end

  field :days_remaining_in_trial do |agency|
    agency.days_remaining_in_trial
  end

  field :active do |agency|
    agency.active?
  end

  # Extended view — for admin/settings page
  view :with_stats do
    include_view :default

    field :created_at do |agency|
      agency.created_at.strftime("%Y-%m-%d")
    end

    field :user_count do |agency|
      agency.users.active.count
    end
  end
end
