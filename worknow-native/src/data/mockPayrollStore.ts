import type { ShiftLog, WorkContract } from '../domain/types';
import { mockContracts, mockShiftLogs } from './mock/fixtures';

let contracts = [...mockContracts];
let shiftLogs = [...mockShiftLogs];

export function getMockContractsMutable(): WorkContract[] {
  return contracts;
}

export function getMockShiftLogsMutable(): ShiftLog[] {
  return shiftLogs;
}

export function appendMockContract(contract: WorkContract): void {
  contracts = [contract, ...contracts];
}

export function appendMockShiftLog(shift: ShiftLog): void {
  shiftLogs = [shift, ...shiftLogs];
}

export function updateMockShiftLog(shiftId: string, patch: Partial<ShiftLog>): void {
  shiftLogs = shiftLogs.map((s) => (s.id === shiftId ? { ...s, ...patch, updatedAt: new Date() } : s));
}
