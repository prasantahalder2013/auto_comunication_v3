class Report::AdvancePaymentDetail
  def self.perform
    puts "performing AdvancePaymentDetail Email,SMS,Push job."

    # buyers = User.activated_bidder_buyers
    buyer_companies = Company.buyer_companies
    AdvancePaymentPending.delete_all

    buyer_companies.each do |user_company|
      user = user_company.users.first
      Rails.logger.info "user_company.id: #{user_company.id}"
      Rails.logger.info "https://api.mewamundy.com/api_v4/OfferDetails/checkIfBuyerCompanyAdvancePendingReport?company_id=#{user_company.id}"
      res = %x[curl https://api.mewamundy.com/api_v4/OfferDetails/checkIfBuyerCompanyAdvancePendingReport?company_id=#{user_company.id}]
      begin
        response = JSON.parse(res)
        @response_body = response

        Rails.logger.info @response_body

        @response_body.each do |response_body|
          company_type = user_company.try(:bussiness_type)
          count_threshold = 100000000
          transaction = Transaction.find(response_body["transaction_id"])
          sales_contract = SalesContract.find_by(contract_number: response_body["salescontract_number"])
          u_bid = sales_contract.user_bid
          total_advance_payable = response_body["total_advance_require"]
          total_bid_amount = response_body["total_bid_amount"]
          preference = sales_contract.preference
          balance_advance_payment = response_body["balance_advance_payment"]
          region = sales_contract.region

          sale_price = (u_bid.bid_amount + u_bid.margin + transaction.relative_price).to_i

          # Advance Payment Pending table log for reporting purpose
          if response_body["waiting_for_approval"] == 0
            AdvancePaymentPending.create(
               sales_date: u_bid.created,
               sales_price: sale_price,
               number_of_days_since_sales_was_confirmed: (Date.today.to_datetime - transaction.created.to_datetime).to_i,
               customer_name: user.try(:name),
               company_name: user_company.name,
               company_id: user_company.id,
               sales_contract_number: sales_contract.contract_number,
               material: preference.name,
               origin: region.name,
               contract_quantity: u_bid.bid_quantity,
               advance_to_pay: total_advance_payable,
               advance_received: (total_advance_payable - balance_advance_payment),
               balance_advance_amount: balance_advance_payment,
            )
          end
        end

      rescue Exception => e
        Rails.logger.info e.message
      end

    end

  end
end
