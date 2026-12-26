# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Welcomes', type: :request do
  describe 'GET /index' do
    let!(:event1) { create(:event, start_at: 1.day.from_now) }
    let!(:event2) { create(:event, start_at: 2.days.from_now) }
    let!(:event3) { create(:event, start_at: 3.days.from_now) }
    context '検索条件を指定しないとき' do
      before do
        Event.reindex
        get root_path, params: nil
      end
      it '全件かえってくる' do
        expect(response).to have_http_status(:success)
        expect(response.body).to include event1.name
        expect(response.body).to include event2.name
        expect(response.body).to include event3.name
      end
    end
    context '検索条件を指定したとき' do
      let(:params) do
        {
          event_search_form: {
            start_at: 1.day.from_now
          }
        }
      end
      before do
        Event.reindex
        get root_path, params:
      end
      it '2件だけかえってくる' do
        expect(response).to be_successful
        expect(response.body).not_to include event1.name
        expect(response.body).to include event2.name
        expect(response.body).to include event3.name
      end
    end
    context '日付として読めない start_at を指定したとき' do
      before do
        Event.reindex
        get root_path, params: { event_search_form: { start_at: '2021-99-99' } }
      end
      it '日付を未指定として扱い全件かえってくる' do
        expect(response).to have_http_status(:success)
        expect(response.body).to include event1.name
        expect(response.body).to include event2.name
        expect(response.body).to include event3.name
      end
    end
    context '想定外の型のパラメータを指定したとき' do
      before { Event.reindex }
      it 'event_search_form が文字列や配列でも全件かえってくる' do
        ['abc', ['abc']].each do |event_search_form|
          get root_path, params: { event_search_form: }
          expect(response).to have_http_status(:success)
          expect(response.body).to include(event1.name, event2.name, event3.name)
        end
      end
      it 'start_at が数値や真偽値でも全件かえってくる' do
        [5, true].each do |start_at|
          get root_path, params: { event_search_form: { start_at: } }, headers: { Accept: 'text/html' }, as: :json
          expect(response).to have_http_status(:success)
          expect(response.body).to include(event1.name, event2.name, event3.name)
        end
      end
      it 'page がハッシュでも全件かえってくる' do
        get root_path, params: { page: { a: '1' } }
        expect(response).to have_http_status(:success)
        expect(response.body).to include(event1.name, event2.name, event3.name)
      end
    end
  end
end
