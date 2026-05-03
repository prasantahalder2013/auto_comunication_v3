class Report::BusinessReadyCompanyReportBuyer
  def self.perform
    # Generate for buyer company
    final_list = []
    BusinessReadyBuyerCompanyReport.delete_all
    companies = Company.joins(:country, :users).buyer_companies.select('companies.id,companies.name,companies.city,countries.name as country_name, users.name as bidder_name, users.token as bidder_token').where(users: {is_bidder: true}, companies: {raiting: 'positive'})
    companies.each do |company|
      
      if company.bidder_token
        begin
          res = %x[curl -H "token:#{company.bidder_token}" #{Figaro.env.api_host}/users/isUserKycBankDetailsValid]
          response = JSON.parse(res) 
          if response["status"] == true
            BusinessReadyBuyerCompanyReport.create(
              company_id: company.id,
              name: company.name,
              city: company.city,
              country: company.country_name, 
              bidder_name: company.bidder_name,
              kyc_approved: true,
              bank_approved: true            
            ) 
          elsif response["status"] == false
            BusinessReadyBuyerCompanyReport.create(
              company_id: company.id,
              name: company.name,
              city: company.city,
              country: company.country_name,
              bidder_name: company.bidder_name,
              kyc_approved: response["kyc_approved"],
              bank_approved: response["bank_approved"]
            )
          end

      
          Rails.logger.info response
        rescue Exception => e
      
        end    
      end
      
    end 
    
    # Generate for vendor company
    final_list = []
    BusinessReadyVendorCompanyReport.delete_all
    companies = Company.joins(:country, :users).vendor_companies.select('companies.id,companies.name,companies.city,countries.name as country_name, users.name as bidder_name, users.token as bidder_token').where(users: {is_bidder: true}, companies: {raiting: 'positive'})
    companies.each do |company|
      
      if company.bidder_token
        begin
          res = %x[curl -H "token:#{company.bidder_token}" #{Figaro.env.api_host}/users/isUserKycBankDetailsValid]
          response = JSON.parse(res) 
          if response["status"] == true
            BusinessReadyVendorCompanyReport.create(
              company_id: company.id,
              name: company.name,
              city: company.city,
              country: company.country_name, 
              bidder_name: company.bidder_name,
              kyc_approved: true,
              bank_approved: true            
            ) 
          elsif response["status"] == false
            BusinessReadyVendorCompanyReport.create(
              company_id: company.id,
              name: company.name,
              city: company.city,
              country: company.country_name,
              bidder_name: company.bidder_name,
              kyc_approved: response["kyc_approved"],
              bank_approved: response["bank_approved"]
            )
          end

      
          Rails.logger.info response
        rescue Exception => e
      
        end    
      end
      
    end     
  end
end
