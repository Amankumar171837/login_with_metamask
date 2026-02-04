class User < ApplicationRecord
  validates :eth_address, presence: true, uniqueness: true
  before_create :generate_nonce

  def generate_nonce
    self.nonce = SecureRandom.hex(16)
  end

  def regenerate_nonce!
    update(nonce: SecureRandom.hex(16))
  end
end
