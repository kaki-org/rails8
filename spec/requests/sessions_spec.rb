# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Sessions', type: :request do
  let(:user) { create(:user) }
  describe '#login' do
    before do
      sign_in_as user
    end
    it 'セッションが保持される' do
      expect(session[:user_id]).to eq user.id
    end
    it 'ログイン前のセッションを引き継がない' do
      delete logout_path # flash を積んでログイン前のセッションを作る
      old_session_id = session.id.public_id
      sign_in_as user
      expect(session.id.public_id).not_to eq old_session_id
    end
  end
  describe '退会済みユーザのセッションが残っているとき' do
    let(:event) { create(:event) }
    before do
      sign_in_as user
      user.destroy!
    end
    it 'セッションを破棄し、未ログインとしてイベントを参照できる' do
      get event_path(event)
      expect(response).to have_http_status :ok
      expect(session[:user_id]).to be_nil
    end
    it 'ログインが必要な画面ではトップへ戻す' do
      get new_event_path
      expect(response).to redirect_to root_path
      expect(session[:user_id]).to be_nil
    end
  end
  describe '#logout' do
    before do
      sign_in_as user
      delete logout_path
    end
    it 'セッションが破棄される' do
      expect(session[:user_id]).to eq nil
    end
  end
end
