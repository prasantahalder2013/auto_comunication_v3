class InternalMailer < ApplicationMailer
  default from: 'Metalmann <noreply@metalmanninternational.com>'

  def notification_email
    @user = params[:user]
    @subject = params[:subject]
    @content_body = params[:content_body]
    @business_type = params[:business_type]
    @name_of_user = params[:name_of_user]
    @mail_address_email = params[:mail_address_email]
    
    mail(to: @mail_address_email, subject: @subject, content_body: @content_body, business_type: @business_type)
  end  
  
  def basic_email
    @subject = params[:subject]
    @content_body = params[:content_body]
    @mail_address_email = params[:mail_address_email]
    
    mail(to: @mail_address_email, subject: @subject, content_body: @content_body)
  end
end


