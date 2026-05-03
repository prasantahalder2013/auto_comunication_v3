class Report::CourierDetailsPendingDetails
  def self.perform
    puts "performing CourierDetailsPendingDetails Email,SMS,Push job."

    CourierDetailsPendingDetailsReport.destroy_all

    sql = <<-SQL
    select distinct sc.id as id,
    sc.created as sales_date,
    DATEDIFF(CURDATE(), copy.created) AS number_of_days_since_original_bl_uploaded,
    comp.name AS company_name,
    comp.id AS company_id,
    sc.contract_number,
    i.invoice_number AS invoice_number,
    preferences.name AS material,
    regions.name AS origin_name,
    ic.container_series,
    ic.loaded_metal_weight AS loaded_net_quantity,
    ic.container_number,
    s.date_of_arrival as eta,
    users_bids.bid_amount + users_bids.margin + transactions.relative_price AS sale_price,
    (select name from ports where id IN (select port_id from transactions where id = sc.transaction_id)) AS destination_port_name,
    vcomp.name AS vendor_name,
    vcon.name AS vendor_country,
    users.token as user_token,
    i.id as invoices_id
    from copy_documents cd
    join invoices i on cd.invoice_id = i.id
    join shippings s on s.invoice_id = i.id
    join copy_documents_extra_files org on org.copy_document_id =  cd.id
    left join document_receipts dr on dr.invoice_id = i.id
    join copy_documents_files copy on copy.copy_document_id =  cd.id
    inner join invoice_containers ic on ic.invoice_id =i.id
    inner join sales_contracts sc on sc.transaction_id = i.transaction_id
    inner join sales_contract_files scf on scf.sales_contract_id= sc.id
    INNER JOIN transactions ON transactions.id = sc.transaction_id
    INNER JOIN users_bids ON users_bids.id = transactions.users_bid_id
    INNER JOIN companies comp ON comp.id = transactions.company_id
    INNER JOIN bids ON bids.id = users_bids.bid_id
    LEFT JOIN companies vcomp ON vcomp.id = bids.company_id
    INNER JOIN countries vcon ON vcon.id = vcomp.country_id
    INNER JOIN packages ON packages.id = bids.package_id
    INNER JOIN preferences ON preferences.id = bids.prefference_id
    INNER JOIN regions ON packages.origin_id = regions.id
    LEFT JOIN users ON users.id = users_bids.user_id
    where org.file_category ='original_bill_loading'
    and IFNULL(dr.courier_number,'')=''
    AND org.created < DATE_SUB(NOW(), INTERVAL 3 DAY)
    AND sc.approve!='2'
    GROUP BY ic.container_number
    ORDER by org.created DESC;
    SQL

    records_array = SalesContract.find_by_sql(sql)

    records_array.each do |r|
      invoices_id = r.invoices_id
      user_token = r.user_token
      Rails.logger.info "token:#{user_token}"
      Rails.logger.info "https://api.mewamundy.com/api_v4/payment/invoice_payment/#{invoices_id}"
      url = "https://api.mewamundy.com/api_v4/payment/invoice_payment/#{invoices_id}"
      res = %x[curl -H token:#{user_token} #{url}]
      res_json = JSON.parse(res)

      begin
        # if (res_json["body"]["invoice_details"]["invoice_amount"].to_f - res_json["body"]["invoice_details"]["total_paid"].to_f) > 100
        if res_json["body"]["invoice_details"]["balance_payment"].to_f > 100
          CourierDetailsPendingDetailsReport.create(
            sales_date: r.sales_date,
            number_of_days_since_original_bl_uploaded: r.number_of_days_since_original_bl_uploaded,
            company_name: r.company_name,
            company_id: r.company_id,
            contract_number: r.contract_number,
            invoice_number: r.invoice_number,
            material: r.material,
            origin_name: r.origin_name,
            container_series: r.container_series,
            loaded_net_quantity: r.loaded_net_quantity,
            container_number: r.container_number,
            eta: r.eta,
            sale_price: r.sale_price,
            destination_port_name: r.destination_port_name,
            vendor_name: r.vendor_name,
            vendor_country: r.vendor_country
          )

        end
      rescue Exception => e
        puts "----------------------------------------------------------------------------------------"
        puts res
        puts res_json["body"]
        puts "----------------------------------------------------------------------------------------"
      end


    end
  end
end
