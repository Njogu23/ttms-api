# app/blueprints/base_blueprint.rb
class BaseBlueprint < Blueprinter::Base
    # Global date formatting — all blueprints inherit this
    # Usage in child blueprints: field :created_at, datetime_format: "%Y-%m-%d"
  
    # You can add shared fields or transforms here later
    # e.g. transform MyGlobalTransform
  end