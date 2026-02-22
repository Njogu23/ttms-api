# app/blueprints/user_blueprint.rb
class UserBlueprint < BaseBlueprint 
  
  fields :id, :email, :first_name, :last_name, :role, :active

  field :full_name do |user|
    user.full_name
  end

  field :last_active_at do |user|
    user.last_active_at&.strftime("%Y-%m-%d %H:%M")
  end

  view :with_agency do
    include_view :default

    association :agency, blueprint: AgencyBlueprint
  end

  view :minimal do
    fields :id, :full_name, :email, :role
  end
end