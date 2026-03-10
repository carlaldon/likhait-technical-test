require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
    let!(:expense1) { Expense.create!(description: "Lunch", amount: 100.00, category: food_category, date: Date.yesterday) }
    let!(:expense2) { Expense.create!(description: "Taxi", amount: 50.00, category: transport_category, date: Date.today) }

    it "returns all expenses with category information" do
      get "/api/expenses"
      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end

    it "returns expenses ordered by date descending" do
      get "/api/expenses"
      json = JSON.parse(response.body)
      expect(json.first["id"]).to eq(expense2.id)
      expect(json.last["id"]).to eq(expense1.id)
    end
  end

  describe "POST /api/expenses" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          expense: {
            description: "Team Lunch",
            amount: 150.50,
            category_id: food_category.id,
            date: Date.today
          }
        }
      end

      it "creates a new expense" do
        expect {
          post "/api/expenses", params: valid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["description"]).to eq("Team Lunch")
      end
    end

    context "with invalid parameters" do
      it "rejects negative amounts" do
        invalid_params = {
          expense: {
            description: "Invalid expense",
            amount: -100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "rejects empty descriptions" do
        invalid_params = {
          expense: {
            description: "",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    describe "PUT /api/expenses/:id" do
      let!(:expense) { Expense.create!(description: "Lunch", amount: 100.00, category: food_category, date: Date.today) }

      it "updates an expense" do
        put "/api/expenses/#{expense.id}", params: { expense: { description: "Updated Lunch" } }, as: :json
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)["description"]).to eq("Updated Lunch")
      end

      it "returns 404 for missing expense" do
        put "/api/expenses/99999", params: { expense: { description: "Ghost" } }, as: :json
        expect(response).to have_http_status(:not_found)
      end
    end

    describe "DELETE /api/expenses/:id" do
      let!(:expense) { Expense.create!(description: "Lunch", amount: 100.00, category: food_category, date: Date.today) }

      it "deletes an expense" do
        delete "/api/expenses/#{expense.id}"
        expect(response).to have_http_status(:no_content)
      end

      it "returns 404 for missing expense" do
        delete "/api/expenses/99999"
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
