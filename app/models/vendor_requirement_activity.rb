class VendorRequirementActivity < ApplicationRecord
  belongs_to :requirement, foreign_key: :requirement_id
  belongs_to :requirement_vw, class_name: 'Vw::MmRequirement', foreign_key: :requirement_id
end
