# frozen_string_literal: true

class Api::MedicationsController < Api::BaseController
  before_action :set_medication, only: [:show, :update, :destroy]

  def index
    medications = if params[:elder_id].present?
                    Elder.find(params[:elder_id]).medications.order(created_at: :desc)
                  else
                    Medication.all.order(created_at: :desc)
                  end
    render json: medications
  end

  def show
    render json: @medication
  end

  def create
    medication = if params[:elder_id].present?
                   Elder.find(params[:elder_id]).medications.new(medication_params)
                 else
                   Medication.new(medication_params)
                 end

    if medication.save
      render json: medication, status: :created
    else
      render json: { errors: medication.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @medication.update(medication_params)
      render json: @medication
    else
      render json: { errors: @medication.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @medication.destroy
    head :no_content
  end

  private

  def set_medication
    @medication = Medication.find(params[:id])
  end

  def medication_params
    params.require(:medication).permit(:name, :dosage, :frequency, :start_date, :end_date, :instructions, :active, :elder_id)
  end
end
