const filters = document.querySelector("#filters");
if (filters) {
    const list = document.querySelector("#product-list");
    const cards = Array.from(list.querySelectorAll(".product"));
    const search = document.querySelector("#search");
    const category = document.querySelector("#category");
    const ordering = document.querySelector("#ordering");

    function updateCatalog() {
        const query = search.value.trim().toLowerCase();
        const sorted = cards.slice();
        if (ordering.value !== "0") {
            sorted.sort((a, b) => {
                const first = a.querySelector("a").dataset.price;
                const second = b.querySelector("a").dataset.price;
                return (first - second) * Number(ordering.value);
            });
        }
        let count = 0;
        for (const card of sorted) {
            const data = card.querySelector("a").dataset;
            const text = (data.name + " " + data.description).toLowerCase();
            card.hidden = !text.includes(query) || (category.value !== "" && data.category !== category.value);
            if (!card.hidden) count += 1;
            list.append(card);
        }
        document.querySelector(".heading span").textContent = "Моделей: " + count;
        document.querySelector("#empty").hidden = count > 0;
    }

    filters.addEventListener("input", updateCatalog);
    updateCatalog();
}

for (const option of document.querySelectorAll("input[name=stock]")) {
    option.addEventListener("change", () => {
        const quantity = option.form.elements.quantity;
        quantity.max = option.dataset.max;
        quantity.value = 1;
    });
}

const dialog = document.querySelector("#confirmation");
for (const form of document.querySelectorAll("form[data-confirm]")) {
    form.addEventListener("submit", event => {
        event.preventDefault();
        dialog.querySelector("p").textContent = form.dataset.confirm;
        dialog.returnValue = "";
        dialog.onclose = () => {
            if (dialog.returnValue === "ok") form.submit();
        };
        dialog.showModal();
    });
}
