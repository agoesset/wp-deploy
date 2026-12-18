const copyButton = document.querySelector(".copy-button");
const installCode = document.querySelector("#install-code");
const copyStatus = document.querySelector("#copy-status");

if (navigator.clipboard?.writeText) {
    copyButton.hidden = false;

    copyButton.addEventListener("click", async () => {
        try {
            await navigator.clipboard.writeText(installCode.textContent);
            copyStatus.textContent = "Perintah disalin.";
        } catch {
            copyStatus.textContent = "Gagal menyalin. Pilih teks perintah dan salin secara manual.";
        }
    });
}
