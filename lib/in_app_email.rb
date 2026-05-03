# Usage
# email = InAppEmail.new("Bids & Offers","import","some test subject","sometest message",User.first)
# email.deliver
class InAppEmail
  OTHERS = "Others"
  def initialize(department=OTHERS, company_type, subject, message, receiver)
    @sender = User.find_by(email: ENV["DEFAULT_SENDER_EMAIL"])
    begin
      @department = MetalmanDepartment.find_by!(name: department)
    rescue 
      @department = MetalmanDepartment.find_by!(name: OTHERS)
    end
    @company_type = company_type
    @subject = subject
    @message = message
    @receiver = receiver
  end

  attr_accessor :sender, :department, :company_type, :subject, :message, :receiver 
  
  def deliver
    begin
      if company_type == "import" # for buyer   
        email = Email.new(
          subject: subject, 
          parent_id: 0, 
          message: message,
          metalman_department_id: department.id,
          sender_id: sender.id,
          receiver_id: receiver.id,
          created: Time.zone.now, 
          modified: Time.zone.now
        )    
        # is_read_by_admin: true
    
        if email.save
          UserEmail.create(
            user_id: sender.id, 
            email_id: email.id, 
            is_bookmarked: false, 
            is_archived: false, 
            created: Time.zone.now, 
            modified: Time.zone.now
          )
        end       
      elsif company_type == "export" # for vendor                     
        email = VendorEmail.new(
          subject: subject, 
          parent_id: 0, 
          message: message,
          metalman_department_id: department.id,
          sender_id: sender.id,
          receiver_id: receiver.id,
          created: Time.zone.now, 
          modified: Time.zone.now
        )    
        # is_read_by_admin: true
    
        if email.save
          VendorUserEmail.create(
            user_id: sender.id, 
            email_id: email.id, 
            is_bookmarked: false, 
            is_archived: false, 
            created: Time.zone.now, 
            modified: Time.zone.now
          )
        end        
      end        
    rescue
      Rails.logger.info "Unable to create in app email."
    end      
  end
end
