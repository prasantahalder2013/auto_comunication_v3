class TellAfriendVendor < ApplicationRecord
  self.table_name = "vendor_tell_afriend"

  def id
    self.seq_id
  end
  
  def name
    self.customer_name
  end

  def email
    self.customer_email
  end
  
  def phone
    self.customer_mobile_no
  end   
end
