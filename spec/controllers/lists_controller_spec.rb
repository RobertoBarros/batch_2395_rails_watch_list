require 'rails_helper'
begin
  require "lists_controller"
rescue LoadError
end

if defined?(ListsController)
  RSpec.describe ListsController, type: :controller do
    let(:valid_attributes) do
      {
        name: "Comedy"
      }
    end

    let(:invalid_attributes) do
      { name: "" }
    end

    describe "GET index" do
      it "assigns all lists as @lists" do
        list = List.create! valid_attributes
        get :index, params: {}
        expect(assigns(:lists)).to eq([list])
      end
    end

    describe "GET show" do
      it "assigns the requested list as @list" do
        list = List.create! valid_attributes
        get :show, params: { id: list.to_param }
        expect(assigns(:list)).to eq(list)
      end

      context "when rendering a movie card" do
        render_views

        it "shows all associated genres and omits badges for movies without genres" do
          list = List.create! valid_attributes
          movie = Movie.create!(title: "Comedy movie", overview: "A comedy", poster_url: "https://example.com/comedy.jpg")
          movie.genres.create!(name: "Drama")
          movie.genres.create!(name: "Comedy")
          other_movie = Movie.create!(title: "Other movie", overview: "Another movie", poster_url: "https://example.com/other.jpg")
          list.bookmarks.create!(movie: movie, comment: "Very funny")
          list.bookmarks.create!(movie: other_movie, comment: "Worth watching")

          get :show, params: { id: list.to_param }

          cards = Nokogiri::HTML(response.body).css(".movie-img").to_h do |image|
            [image["alt"], image.parent.parent]
          end
          expect(cards.fetch(movie.title).css(".movie-genre-badge").map { |badge| badge.text.strip }).to eq(%w[Comedy Drama])
          expect(cards.fetch(other_movie.title).css(".movie-genre-badge")).to be_empty
        end

        it "shows a 100-character preview and provides the full overview for the tooltip" do
          list = List.create! valid_attributes
          overview = ('A "comedy" about friends & family. ' * 5).strip
          movie = Movie.create!(title: "Comedy movie", overview: overview, poster_url: "https://example.com/poster.jpg")
          list.bookmarks.create!(movie: movie, comment: "Very funny")

          get :show, params: { id: list.to_param }

          preview = Nokogiri::HTML(response.body).at_css('[data-controller="tooltip"]')
          expect(preview).to be_present
          expect(preview.text.strip).to eq("#{overview[0, 97]}...")
          expect(preview["data-tooltip-title-value"]).to eq(overview)
          expect(preview["data-bs-placement"]).to eq("bottom")
        end
      end
    end

    describe "GET new" do
      it "assigns a new list as @list" do
        get :new, params: {}
        expect(assigns(:list)).to be_a_new(List)
      end
    end

    describe "POST create" do
      describe "with valid params" do
        it "creates a new List" do
          expect {
            post :create, params: { list: valid_attributes}
          }.to change(List, :count).by(1)
        end

        it "assigns a newly created list as @list" do
          post :create, params: { list: valid_attributes}
          expect(assigns(:list)).to be_a(List)
          expect(assigns(:list)).to be_persisted
        end

        it "redirects to the created list" do
          post :create, params: { list: valid_attributes}
          expect(response).to redirect_to(List.last)
        end
      end

      describe "with invalid params" do
        it "assigns a newly created but unsaved list as @list" do
          post :create, params: { list: invalid_attributes}
          expect(assigns(:list)).to be_a_new(List)
        end

        it "re-renders the 'new' template" do
          post :create, params: { list: invalid_attributes}
          expect(response).to render_template("new")
        end
      end
    end
  end

else
  describe "ListsController" do
    it "should exist" do
      expect(defined?(ListsController)).to eq(true)
    end
  end
end
