# ONT Konfigurator - Refactoring

## Struktura projektu (po refaktoryzacji)

```
ONTConfigurator/
├── Sources/
│   ├── main.swift                          # Entry point
│   ├── Models/
│   │   ├── ConfigMode.swift                # Enum: tagged/untagged
│   │   └── VlanConfig.swift                # VlanConfig, Route, RoutePrefix, VlanDatabase
│   ├── Services/
│   │   ├── ConfigGenerator.swift           # Generowanie konfiguracji + walidacja
│   │   └── MacAddressValidator.swift       # Walidacja i normalizacja MAC
│   └── UI/
│       ├── ONTAppDelegate.swift            # App delegate (uproszczony)
│       ├── ONTWindowController.swift       # Okno + formularz
│       └── MenuBuilder.swift               # Budowa menu aplikacji
```

## Wprowadzone zmiany

### 1. Separacja odpowiedzialności (SRP)
- **Przed:** Jeden monolityczny plik ~250 linii, wszystko w `ONTAppDelegate`
- **Po:** 7 plików, każdy z jasno zdefiniowaną odpowiedzialnością

### 2. Modele danych
- `ConfigMode` — enum zamiast magic numbers (0/1)
- `VlanConfig` — struct z protokołami `Equatable` + `Codable` (gotowe do serializacji)
- `Route` — parsowany identyfikator trasy z `Comparable` (naturalne sortowanie)
- `VlanDatabase` — singleton z typowanym słownikiem `[Route: VlanConfig]`

### 3. Walidacja danych
- **Przed:** Brak walidacji MAC, brak sprawdzania czy ONT ID jest liczbą
- **Po:** `MacAddressValidator` z pełną walidacją:
  - 4 formaty MAC (colon, hyphen, Cisco dot, surowy hex)
  - Normalizacja do jednolitego formatu `AA:BB:CC:DD:EE:FF`
- `ConfigGenerator.ValidationError` — enum z `LocalizedError`
- ONT ID sprawdzane czy jest liczbą całkowitą

### 4. Architektura UI
- `ONTWindowController` zamiast zarządzania oknem w delegacie
- `MenuBuilder` — wydzielona logika budowy menu
- `ONTAppDelegate` uproszczony do 15 linii

### 5. Sortowanie tras
- **Przed:** Funkcja `routeSortKey` ze string-based sortowaniem
- **Po:** `Route: Comparable` z natywnym porównywaniem (prefix → major → minor)

### 6. Bezpieczeństwo
- `outputText.isEditable = false` — użytkownik nie edytuje wygenerowanego outputu
- `@available(*, unavailable) required init?(coder:)` — zabezpieczenie przed NSCoder

### 7. UX
- Tooltips na polach (format MAC, opis ONT ID)
- Komunikaty błędów po polsku z konkretnymi informacjami co jest nie tak
- Checkmark w statusie kopiowania (✓)
- Pozycja "O programie" w menu

### 8. Jakość kodu
- Polskie znaki w UI (ą, ę, ó, ś, ź, ż, ć) zamiast ASCII
- MARK komentarze do nawigacji w Xcode
- Dokumentacja DocC dla publicznych typów
- Eliminacja force-unwrap gdzie możliwe
- Spójne nazewnictwo metod
