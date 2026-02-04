class AuthController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [ :login ] # Depending on frontend setup, might need this or proper CSRF

  def nonce
    # Ensure address is present
    return render json: { error: "Address required" }, status: :unprocessable_entity if params[:eth_address].blank?

    user = User.find_or_create_by(eth_address: params[:eth_address])

    if user.persisted?
      render json: { nonce: user.nonce }
    else
      render json: { error: "Could not create user" }, status: :unprocessable_entity
    end
  end

  def login
    eth_address = params[:eth_address]
    signature = params[:signature]

    user = User.find_by(eth_address: eth_address)

    if user.present?
      # Verify signature
      # Message to sign usually includes the nonce
      message = "Sign this message to login. Nonce: #{user.nonce}"

      # Using eth gem to verify
      # Eth::Signature.verify(message, signature, eth_address) returns boolean or address
      # Note: signature verification might need Personal signature prefix depending on frontend implementation (ethers.js signer.signMessage adds it)

      begin
        recovered_key = Eth::Signature.personal_recover(message, signature)
        recovered_address = Eth::Util.public_key_to_address(recovered_key).to_s

        Rails.logger.info "DEBUG: Expected: #{eth_address} | Recovered: #{recovered_address}"

        # Check if recovered address matches the user's address (case insensitive)
        is_valid = recovered_address.downcase == eth_address.downcase


        if is_valid
          session[:user_id] = user.id
          user.regenerate_nonce! # Important to prevent replay attacks
          render json: { message: "Logged in successfully", user: user }
        else
          render json: { error: "Invalid signature" }, status: :unauthorized
        end
      rescue => e
        render json: { error: "Verification failed: #{e.message}" }, status: :unauthorized
      end
    else
      render json: { error: "User not found" }, status: :not_found
    end
  end

  def logout
    reset_session
    render json: { message: "Logged out successfully" }
  end
end
