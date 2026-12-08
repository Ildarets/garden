import {describe, expect, it} from "vitest";

import {
  addDaysToDateKey,
  dateKeyInTimeZone,
  dateKeyToUtcDate,
} from "../src/date";

describe("календарные даты", () => {
  it("переходит через конец месяца", () => {
    expect(addDaysToDateKey("2026-02-28", 1)).toBe("2026-03-01");
  });

  it("учитывает високосный год", () => {
    expect(addDaysToDateKey("2028-02-28", 1)).toBe("2028-02-29");
  });

  it("отклоняет несуществующую дату", () => {
    expect(() => addDaysToDateKey("2026-02-31", 1)).toThrow(
      "Несуществующая календарная дата",
    );
  });

  it("строит ключ в заданном часовом поясе", () => {
    const instant = new Date("2026-12-31T22:30:00.000Z");
    expect(dateKeyInTimeZone(instant, "Europe/Moscow")).toBe("2027-01-01");
  });

  it("преобразует ключ в полночь UTC", () => {
    expect(dateKeyToUtcDate("2026-05-04").toISOString()).toBe(
      "2026-05-04T00:00:00.000Z",
    );
  });
});

