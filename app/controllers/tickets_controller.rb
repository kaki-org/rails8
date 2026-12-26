# frozen_string_literal: true

class TicketsController < ApplicationController
  def new
    raise ActionController::RoutingError, 'ログイン状態で TicketController#new にアクセス'
  end

  def create
    event = Event.find(params[:event_id])
    @ticket = current_user.tickets.build do |t|
      t.event = event
      t.comment = ticket_params[:comment]
    end
    redirect_to event, notice: 'このイベントに参加表明しました' if @ticket.save
  rescue ActiveRecord::RecordNotUnique
    redirect_to event, alert: 'このイベントには既に参加表明しています'
  end

  def destroy
    ticket = current_user.tickets.find_by(event_id: params[:event_id])
    if ticket
      ticket.destroy!
      redirect_to event_path(params[:event_id]), notice: 'このイベントの参加をキャンセルしました'
    else
      redirect_to event_path(params[:event_id]), alert: 'このイベントには参加表明していません'
    end
  end

  private

  def ticket_params
    params.expect(ticket: [:comment])
  end
end
