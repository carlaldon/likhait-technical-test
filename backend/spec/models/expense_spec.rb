require 'rails_helper'

RSpec.describe Expense, type: :model do
  let(:category) { Category.create!(name: "Food") }

  it "is valid with valid attributes" do
    expense = Expense.new(description: "Lunch", amount: 10.00, date: Date.today, category: category)
    expect(expense).to be_valid
  end

  it "is invalid without a description" do
    expense = Expense.new(amount: 10.00, date: Date.today, category: category)
    expect(expense).not_to be_valid
  end

  it "is invalid with a negative amount" do
    expense = Expense.new(description: "Lunch", amount: -1, date: Date.today, category: category)
    expect(expense).not_to be_valid
  end

  it "is invalid without a date" do
    expense = Expense.new(description: "Lunch", amount: 10.00, category: category)
    expect(expense).not_to be_valid
  end

  it "is invalid without a category" do
    expense = Expense.new(description: "Lunch", amount: 10.00, date: Date.today)
    expect(expense).not_to be_valid
  end
end
