# ECG-ID Dataset

This project uses the ECG-ID Database provided by PhysioNet.

**Official dataset:**  
https://physionet.org/content/ecgiddb/1.0.0/

## Dataset Usage

The dataset is not included in this GitHub repository.

To run the MATLAB scripts:

1. Download the ECG-ID Database from PhysioNet.
2. Extract the dataset.
3. Place the dataset files inside this `data` directory.
4. Make sure the following file structure is available:

```text
data/
└── ECG-ID Dataset/
    └── Person_01/
        ├── rec_1.dat
        └── rec_1.hea
```

The project uses the first ECG channel from record `rec_1`.

## License and Attribution

The ECG-ID Database is distributed under the Open Data Commons Attribution License (ODC-By) v1.0.

Please refer to the official PhysioNet page for dataset details and licensing information.