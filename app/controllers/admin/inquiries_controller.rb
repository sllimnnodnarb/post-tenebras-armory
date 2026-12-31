class Admin::InquiriesController < Admin::BaseController
  before_action :set_inquiry, only: %i[show update destroy]

  def index
    @inquiries = Inquiry.includes(:product).newest_first
  end

  def show
  end

  def update
    if @inquiry.update(inquiry_params)
      redirect_to admin_inquiry_path(@inquiry), notice: "Inquiry marked #{@inquiry.status}."
    else
      flash.now[:alert] = @inquiry.errors.full_messages.to_sentence
      render :show, status: :unprocessable_entity
    end
  end

  def destroy
    @inquiry.destroy
    redirect_to admin_inquiries_path, notice: "Inquiry deleted."
  end

  private

  def set_inquiry
    @inquiry = Inquiry.find(params[:id])
  end

  def inquiry_params
    params.require(:inquiry).permit(:status)
  end
end
