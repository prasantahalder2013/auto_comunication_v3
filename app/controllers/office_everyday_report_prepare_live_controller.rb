class OfficeEverydayReportPrepareLiveController < ApplicationController
  # GET  /office_everyday_report_prepare_live/:id(.:format)
  def show
    func_name = params[:id]
    output = OfficeEverydayReportPrepareLive.new.send(func_name)
    render json: output
  end
end
