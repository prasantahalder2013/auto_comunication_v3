class AddTotalNoRequirementToOfficeEverydayReports < ActiveRecord::Migration[5.2]
  def change
    add_column :office_everyday_reports, :total_no_requirement, :integer
    add_column :office_everyday_reports, :total_no_offers, :integer
  end
end
