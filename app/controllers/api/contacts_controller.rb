# frozen_string_literal: true

class Api::ContactsController < Api::BaseController
  before_action :set_contact, only: [:show, :update, :destroy]

  def index
    contacts = if params[:elder_id].present?
                 Elder.find(params[:elder_id]).contacts.order(created_at: :desc)
               else
                 Contact.all.order(created_at: :desc)
               end
    render json: contacts
  end

  def show
    render json: @contact
  end

  def create
    contact = if params[:elder_id].present?
                Elder.find(params[:elder_id]).contacts.new(contact_params)
              else
                Contact.new(contact_params)
              end

    if contact.save
      render json: contact, status: :created
    else
      render json: { errors: contact.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @contact.update(contact_params)
      render json: @contact
    else
      render json: { errors: @contact.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @contact.destroy
    head :no_content
  end

  private

  def set_contact
    @contact = Contact.find(params[:id])
  end

  def contact_params
    params.require(:contact).permit(:name, :relationship, :phone, :email, :address, :is_emergency_contact, :notes, :elder_id)
  end
end
