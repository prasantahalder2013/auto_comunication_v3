class Requirement < ApplicationRecord
  has_one :vw_mm_requirement, class_name: "Vw::MmRequirement", foreign_key: 'id'
end
