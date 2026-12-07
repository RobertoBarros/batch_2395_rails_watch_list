require "zlib"

module ApplicationHelper
  def genre_badge_hue(genre)
    Zlib.crc32(genre.name) % 360
  end
end
