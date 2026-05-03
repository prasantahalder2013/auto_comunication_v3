class VendorMailer < ApplicationMailer
  default from: 'Metalmann <business@mscmetalmann.com>'

  def notification_email
    @user = params[:user]
    @subject = params[:subject]
    @content_body = params[:content_body]
    @business_type = params[:business_type]
    @name_of_user = params[:name_of_user]
    @mail_address_email = params[:mail_address_email]
    @new_email_layout = params[:new_email_layout]
    @communication_identifier = params[:communication_identifier]

    if @communication_identifier.present?
      content_id = register_email_content(@content_body)
      unique_args = { communication_identifier: @communication_identifier, usertype: @business_type }
      unique_args[:content_id] = content_id if content_id.present?
      headers['X-SMTPAPI'] = { unique_args: unique_args }.to_json
    end

    mail(to: @mail_address_email, subject: @subject, content_body: @content_body, business_type: @business_type, new_email_layout: @new_email_layout)
  end

  def basic_email
    @subject = params[:subject]
    @content_body = params[:content_body]
    @mail_address_email = params[:mail_address_email]

    mail(to: @mail_address_email, subject: @subject, content_body: @content_body)
  end
end
