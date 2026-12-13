class Word < ApplicationRecord
  default_scope { where(deleted_at: nil) }
  belongs_to :user

  has_many :word_tags
  has_many :tags, through: :word_tags
  has_many :synonyms
  accepts_nested_attributes_for :synonyms,
    allow_destroy: true, reject_if: :all_blank

  has_one_attached :image

  validates :word, :meaning, presence: true
  validates :word, uniqueness: {
    scope: :user_id,
    conditions: -> { where(deleted_at: nil) }
  }

  validate :acceptable_image

  private

  def acceptable_image
    return unless image.attached?

    unless image.content_type.in?(%w[image/jpeg image/png image/gif image/webp])
      errors.add(:image, "はJPEG、PNG、GIF、WebP形式にしてください")
    end

    if image.byte_size > 5.megabytes
      errors.add(:image, "は5MB以下にしてください")
    end
  end
end
