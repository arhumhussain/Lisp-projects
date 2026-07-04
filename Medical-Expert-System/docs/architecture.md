# System Architecture

The Medical Expert System is structured into several components:

1. **Core**: Defines data models (Patient, Symptom, Disease, Diagnosis, Session).
2. **Knowledge Base**: Holds rules, symptoms, and diseases.
3. **Inference Engine**: Responsible for matching conditions and calculating certainty factor (CF) scores.
4. **Persistence**: Saves and loads the databases to/from the filesystem.
5. **UI**: Console-based interface for user interaction.
