# frozen_string_literal: true

class Api::AppointmentsController < Api::BaseController
  before_action :set_appointment, only: [:show, :update, :destroy]

  def index
    appointments = if params[:elder_id].present?
                     Elder.find(params[:elder_id]).appointments.order(date: :desc)
                   else
                     Appointment.all.order(date: :desc)
                   end
    render json: appointments
  end

  def show
    render json: @appointment
  end

  def create
    appointment = if params[:elder_id].present?
                     Elder.find(params[:elder_id]).appointments.new(appointment_params)
                   else
                     Appointment.new(appointment_params)
                   end

    if appointment.save
      render json: appointment, status: :created
    else
      render json: { errors: appointment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @appointment.update(appointment_params)
      render json: @appointment
    else
      render json: { errors: @appointment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @appointment.destroy
    head :no_content
  end

  private

  def set_appointment
    @appointment = Appointment.find(params[:id])
  end

  def appointment_params
    params.require(:appointment).permit(:title, :date, :time, :location, :doctor_name, :notes, :reminder_sent, :elder_id)
  end
end
