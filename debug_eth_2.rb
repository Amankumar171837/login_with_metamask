require 'eth'

message = "Sign this message to login. Nonce: 123456"
signature = "0xb535422d0361138240f951556942621cb64299b00511d73105ff7cc5987114b0177728639250af7dd9c9343846618d3615437873b9e59bf1712a417647225c561c"
expected_address = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8".downcase

puts "--- Debugging Eth::Signature ---"
begin
  recovered_key = Eth::Signature.personal_recover(message, signature)
  puts "Recovered (raw return): #{recovered_key}"

  if recovered_key.match?(/^0x[a-fA-F0-9]{130}$/) || recovered_key.match?(/^[a-fA-F0-9]{130}$/) || recovered_key.length > 42
      puts "It looks like a Public Key hex string"
      address = Eth::Util.public_key_to_address(recovered_key)
      puts "Converted Address: #{address}"
      puts "Match? #{address.to_s.downcase == expected_address}"
  else
      puts "It might be an address or something else"
  end

rescue => e
  puts "Error: #{e.message}"
end
