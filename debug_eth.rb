require 'eth'

# Logic from AuthController
# message = "Sign this message to login. Nonce: #{user.nonce}"

# generated via ethers.js for testing
# private_key = '0x...' (random)
# address: 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 (Hardhat Account #1)
# message: "Sign this message to login. Nonce: 123456"
# signature: 0xb535422d0361138240f951556942621cb64299b00511d73105ff7cc5987114b0177728639250af7dd9c9343846618d3615437873b9e59bf1712a417647225c561c

message = "Sign this message to login. Nonce: 123456"
signature = "0xb535422d0361138240f951556942621cb64299b00511d73105ff7cc5987114b0177728639250af7dd9c9343846618d3615437873b9e59bf1712a417647225c561c"
expected_address = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8".downcase

puts "--- Debugging Eth::Signature ---"
begin
  recovered_key = Eth::Signature.personal_recover(message, signature)
  puts "Recovered (raw return): #{recovered_key}"

  if recovered_key.is_a?(Eth::Key)
     puts "Recovered is an Eth::Key object"
     puts "Address: #{recovered_key.address}"
  else
     puts "Recovered might be address string? Class: #{recovered_key.class}"
  end

  # Try to see if it matches
  match = recovered_key.to_s.downcase == expected_address
  puts "Direct Match? #{match}"

  if !match && recovered_key.respond_to?(:address)
      match2 = recovered_key.address.to_s.downcase == expected_address
      puts "Address Match? #{match2}"
  end
rescue => e
  puts "Error: #{e.message}"
  puts e.backtrace
end
