# frozen_string_literal: true

class Api::RemindersController < Api::BaseController
  before_action :set_reminder, only: [:show, :update, :destroy]

  def index
    reminders = if params[:medication_id].present?
                  Medication.find(params[:medication_id]).reminders.order(scheduled_at: :desc)
                else
                  Reminder.all.order(scheduled_at: :desc)
                end
    render json: reminders
  end

  def show
    render json: @reminder
  end

  def create
    reminder = if params[:medication_id].present?
                Medication.find(params[:medication_id]).reminders.new(reminder_params)
              else
                Reminder.new(reminder_params)
              end

    if reminder.save
      render json: reminder, status: :created
    else
      render json: { errors: reminder.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @reminder.update(reminder_params)
      render json: @reminder
    else
      render json: { errors: @reminder.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @reminder.destroy
    head :no_content
  end

  private

  def set_reminder
    @reminder = Reminder.find(params[:id])
  end

  def reminder_params
    params.require(:reminder).permit(:title, :message, :scheduled_at, :sent, :medication_id)
  end
end
