class SalesContract < ApplicationRecord

 belongs_to :mm_transaction, class_name: "Transaction", foreign_key: "transaction_id"
 has_many :sales_contract_files

#  ignore_autocommunication == false should be considered only

default_scope { where(ignore_autocommunication: false) }

  def container_id
    begin
      transaction = Transaction.find(self.transaction_id)
      invoice = Invoice.find(transaction_id: transaction.id)
      invoice_container = InvoiceContainer.find(invoice_id: invoice.id).first

      return invoice_container.id
    rescue Exception => e
      return nil
    end
  end

  def user_bid
    transaction = Transaction.find(self.transaction_id)
    bid = UsersBid.find(transaction.users_bid_id)

    return bid
  end

  def bid
    transaction = Transaction.find(self.transaction_id)
    user_bid = UsersBid.find(transaction.users_bid_id)
    bid = Bid.find(user_bid.bid_id)

    return bid
  end

  def transaction
    transaction = Transaction.find_by(id: self.transaction_id)
  end

  def preference
    transaction = Transaction.find(self.transaction_id)
    user_bid = UsersBid.find(transaction.users_bid_id)
    bid = Bid.find(user_bid.bid_id)

    return bid.preference
  end

  def region
    #u_bid.packages.ports.regions
    transaction = Transaction.find(self.transaction_id)
    user_bid = UsersBid.find(transaction.users_bid_id)
    bid = Bid.find(user_bid.bid_id)
    package = Package.find(bid.package_id)
    port = Port.find(package.port_id)
    region = Region.find(package.origin_id)

    return region
  end
end
