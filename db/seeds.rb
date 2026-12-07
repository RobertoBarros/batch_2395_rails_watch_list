require "open-uri"
require "json"

tmdb_url = "https://tmdb.lewagon.com"
base_poster_url = "https://image.tmdb.org/t/p/original"

fetch_json = lambda do |path|
  URI.open("#{tmdb_url}#{path}", open_timeout: 10, read_timeout: 15) do |response|
    JSON.parse(response.read)
  end
end

genre_names = fetch_json.call("/genre/movie/list").fetch("genres").to_h do |genre|
  [genre.fetch("id"), genre.fetch("name")]
end

movies = (1..10).flat_map do |page|
  puts "Fetching movies from page #{page}"
  fetch_json.call("/movie/top_rated?page=#{page}").fetch("results")
end

Movie.transaction do
  puts "Cleaning up movies..."
  Movie.destroy_all

  movies.each do |movie|
    puts "Creating #{movie["title"]}"
    genres = movie.fetch("genre_ids").uniq.map do |id|
      Genre.find_or_create_by!(name: genre_names.fetch(id))
    end

    Movie.create!(
      title: movie["title"],
      overview: movie["overview"],
      poster_url: "#{base_poster_url}#{movie["backdrop_path"]}",
      rating: movie["vote_average"],
      genres: genres
    )
  end
end
puts "#{movies.size} movies imported with genres"
