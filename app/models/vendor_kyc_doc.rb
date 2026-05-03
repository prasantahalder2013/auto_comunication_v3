class VendorKycDoc < ApplicationRecord
  self.table_name = "vendor_kyc_doc"
  
  has_one :vendor_kyc_doc_file
end