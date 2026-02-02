record BodyModelRequest(double HeightCm, double WeightKg);
record BodyRequest(
    double HeightCm,
    double ChestCm,
    double WaistCm,
    double ShoulderCm,
    double SleeveCm,
    double InseamCm,
    string[] ImageIds
);

record TurntableRequest(
    double HeightCm,
    double ChestCm,
    double WaistCm,
    double ShoulderCm,
    double SleeveCm,
    double InseamCm,
    string[] ImageIds,
    int Frames = 24
);

record BodyModelBuildRequest(
    double HeightCm,
    double ChestCm,
    double WaistCm,
    double ShoulderCm,
    double SleeveCm,
    double InseamCm,
    string? ImageId
);
