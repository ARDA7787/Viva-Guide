# User Flow Diagram

This diagram illustrates the primary user journey within the Hyper-Personalised Heritage Story Agent application.

```mermaid
graph TD
    A[App Launch] --> B{Location Permission};
    B -- Granted --> C[Show Interactive Map];
    B -- Denied --> D[Show Error/Instructions];

    C --> E[Display Nearby Heritage Sites];
    E --> F{User Taps on a Site};
    F --> G[Show Site Details & Multimedia];
    G --> H[Play Audio Story];

    C --> I[User Taps Photo Widget];
    I --> J[Open Camera];
    J --> K[Capture Photo];
    K --> L{Image Recognition};
    L -- Success --> M[Display Matched Site Info];
    L -- Failure --> N[Show 'Not Found' Message];
``` 