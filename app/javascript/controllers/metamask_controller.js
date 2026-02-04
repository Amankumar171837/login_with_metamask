import { Controller } from "@hotwired/stimulus"
import * as ethers from "ethers"

export default class extends Controller {
    static targets = ["status", "button"]

    async connect() {
        console.log("Connect button clicked");
        if (typeof window.ethereum !== 'undefined') {
            try {
                this.statusTarget.textContent = "Connecting...";
                const accounts = await window.ethereum.request({ method: 'eth_requestAccounts' });
                const account = accounts[0];
                this.statusTarget.textContent = `Connected: ${account}. Verifying...`;

                await this.authenticate(account);
            } catch (error) {
                console.error(error)
                this.statusTarget.textContent = `Error: ${error.message}`;
            }
        } else {
            this.statusTarget.textContent = "Metamask not found! Please install it.";
        }
    }

    async authenticate(account) {
        try {
            // Get Nonce
            const nonceResponse = await fetch(`/auth/nonce/${account}`);
            if (!nonceResponse.ok) throw new Error("Failed to fetch nonce");
            const { nonce } = await nonceResponse.json();

            // Sign Message
            const provider = new ethers.BrowserProvider(window.ethereum);
            const signer = await provider.getSigner();
            const message = `Sign this message to login. Nonce: ${nonce}`;
            const signature = await signer.signMessage(message);

            // Login
            const loginResponse = await fetch('/auth/login', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-Token': document.querySelector("[name='csrf-token']").content
                },
                body: JSON.stringify({ eth_address: account, signature })
            });

            if (loginResponse.ok) {
                this.statusTarget.textContent = "Login Successful! Redirecting...";
                window.location.reload();
            } else {
                const errorData = await loginResponse.json();
                throw new Error(errorData.error || "Login failed");
            }
        } catch (error) {
            console.error(error);
            this.statusTarget.textContent = `Authentication failed: ${error.message}`;
        }
    }
}
