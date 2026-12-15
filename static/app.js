const form = document.querySelector("#record-form");
const nameInput = document.querySelector("#record-name");
const addButton = document.querySelector("#add-button");
const refreshButton = document.querySelector("#refresh-button");
const feedback = document.querySelector("#feedback");
const recordList = document.querySelector("#record-list");
const emptyState = document.querySelector("#empty-state");
const recordCount = document.querySelector("#record-count");

async function loadRecords() {
  refreshButton.disabled = true;
  emptyState.hidden = false;
  emptyState.textContent = "Loading records...";
  recordList.replaceChildren();
  recordCount.textContent = "-- RECORDS";

  try {
    const response = await fetch("/records");
    if (!response.ok) throw new Error("Records are unavailable right now.");
    const records = await response.json();
    recordCount.textContent = `${records.length} ${records.length === 1 ? "RECORD" : "RECORDS"}`;
    emptyState.hidden = records.length > 0;
    emptyState.textContent = "No records yet.";
    for (const record of records) {
      const item = document.createElement("li");
      const name = document.createElement("span");
      const identifier = document.createElement("span");
      name.textContent = record.name;
      identifier.textContent = `#${record.id}`;
      item.append(name, identifier);
      recordList.append(item);
    }
  } catch (error) {
    emptyState.textContent = "Records are unavailable right now.";
  } finally {
    refreshButton.disabled = false;
  }
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  const name = nameInput.value.trim();
  feedback.classList.remove("success");
  if (!name) {
    feedback.textContent = "Enter a name to continue.";
    nameInput.focus();
    return;
  }
  addButton.disabled = true;
  feedback.textContent = "";
  try {
    const response = await fetch("/records", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name }),
    });
    if (!response.ok) throw new Error("Could not add the record.");
    form.reset();
    feedback.classList.add("success");
    feedback.textContent = "Record added.";
    await loadRecords();
    nameInput.focus();
  } catch (error) {
    feedback.textContent = "Could not add the record. Please try again.";
  } finally {
    addButton.disabled = false;
  }
});

refreshButton.addEventListener("click", loadRecords);
loadRecords();