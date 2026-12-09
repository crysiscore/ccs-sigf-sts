import React from "react";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import VacationFormPage from "./VacationFormPage";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";

let mockRole = "RH";
jest.mock("../../context/AuthContext.jsx", () => ({ useAuth: () => ({ user: { role: mockRole } }) }));
jest.mock("../../services/vacationService", () => ({
  vacationService: {
    calculateBusinessDays: jest.fn(), create: jest.fn(), findById: jest.fn(), update: jest.fn(),
  },
}));
jest.mock("../../services/workerService", () => ({ workerService: { list: jest.fn() } }));

const startDate = "2026-12-12";
const endDate = "2027-01-24";
const workerId = "worker-1";

beforeEach(() => {
  mockRole = "RH";
  jest.useFakeTimers("modern");
  jest.setSystemTime(new Date("2026-12-08T12:00:00Z"));
  jest.clearAllMocks();
  workerService.list.mockResolvedValue([{ id: workerId, fullName: "Colaborador de Teste" }]);
  vacationService.calculateBusinessDays.mockResolvedValue({
    businessDays: 30, totalDays: 44, holidayDays: 0, weekendDays: 14,
  });
  vacationService.findById.mockResolvedValue({ workerId, startDate, endDate, status: "pending" });
});

afterEach(() => jest.useRealTimers());

function renderVacationPage(mode) {
  const initialRoute = mode === "edit" ? "/vacations/42/edit" : "/vacations/new";
  return render(
    <MemoryRouter initialEntries={[initialRoute]}>
      <Routes>
        <Route path="/vacations/new" element={<VacationFormPage mode="create" />} />
        <Route path="/vacations/:requestId/edit" element={<VacationFormPage mode="edit" />} />
        <Route path="/vacations" element={<p>Pedidos</p>} />
      </Routes>
    </MemoryRouter>
  );
}

test("submits a new request even when the end is in the following year", async () => {
  renderVacationPage("create");
  fireEvent.focus(screen.getByPlaceholderText("Pesquisar por nome"));
  fireEvent.mouseDown(await screen.findByRole("button", { name: "Colaborador de Teste" }));
  const start = screen.getByLabelText("Data de Início");
  const end = screen.getByLabelText("Data de Fim");
  expect(start.hasAttribute("max")).toBe(false);
  expect(start.getAttribute("min")).toBe("2026-01-01");

  fireEvent.change(start, { target: { value: startDate } });
  fireEvent.change(end, { target: { value: endDate } });
  expect(end.hasAttribute("max")).toBe(false);
  expect(end.getAttribute("min")).toBe(startDate);
  expect(end.checkValidity()).toBe(true);
  await screen.findByText("30");
  fireEvent.click(screen.getByRole("button", { name: "Guardar Pedido" }));
  await waitFor(() => expect(vacationService.create).toHaveBeenCalledWith(
    expect.objectContaining({ workerId, startDate, endDate })
  ));
});

test("updates the end in January with the original December start", async () => {
  jest.setSystemTime(new Date("2027-01-05T12:00:00Z"));
  renderVacationPage("edit");
  await waitFor(() => expect(screen.getByLabelText("Data de Início").value).toBe(startDate));
  const end = screen.getByLabelText("Data de Fim");
  expect(screen.getByLabelText("Data de Início").checkValidity()).toBe(true);
  fireEvent.change(end, { target: { value: "2028-01-24" } });
  expect(end.checkValidity()).toBe(true);
  await screen.findByText("30");
  fireEvent.click(screen.getByRole("button", { name: "Guardar Alterações" }));
  await waitFor(() => expect(vacationService.update).toHaveBeenCalledWith(
    "42", expect.objectContaining({ startDate, endDate: "2028-01-24" })
  ));
});

test("accepts both dates in a future year when creating a request", async () => {
  renderVacationPage("create");
  fireEvent.focus(screen.getByPlaceholderText("Pesquisar por nome"));
  fireEvent.mouseDown(await screen.findByRole("button", { name: "Colaborador de Teste" }));
  const start = screen.getByLabelText("Data de Início");
  const end = screen.getByLabelText("Data de Fim");
  fireEvent.change(start, { target: { value: "2027-01-11" } });
  fireEvent.change(end, { target: { value: "2027-01-22" } });
  expect(start.checkValidity()).toBe(true);
  expect(end.checkValidity()).toBe(true);
  await waitFor(() => expect(vacationService.calculateBusinessDays).toHaveBeenCalledWith({
    startDate: "2027-01-11", endDate: "2027-01-22",
  }));
  await screen.findByText("30");
  fireEvent.click(screen.getByRole("button", { name: "Guardar Pedido" }));
  await waitFor(() => expect(vacationService.create).toHaveBeenCalledWith(
    expect.objectContaining({ workerId, startDate: "2027-01-11", endDate: "2027-01-22" })
  ));
});

test("does not show the new request form to a supervisor", async () => {
  mockRole = "SUPERVISOR";
  renderVacationPage("create");
  expect(await screen.findByText("Pedidos")).toBeTruthy();
  expect(screen.queryByRole("button", { name: "Guardar Pedido" })).toBeNull();
  expect(vacationService.create).not.toHaveBeenCalled();
});
