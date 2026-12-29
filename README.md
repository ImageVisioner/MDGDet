# MDGDet 

**Multi-Directional Prior-Guided Spatiotemporal Tensor Modeling for Sequential Infrared Small Target Detection**

Chenhua Liu, Shaoxia Ma, Maoyong Li, Hao Li, Xu Liu, Ziyu Guan, and Ping He

MDGDet separates small infrared targets from background clutter across consecutive frames. It models the background as a low-rank tensor, uses directional gradients to suppress structured clutter, and uses local geometric coherence to weight the target response.

[Visual comparisons](#visual-comparisons) · [Project structure](#project-structure) · [Run the MATLAB demo](#run-the-matlab-demo)

## Visual comparisons

The panels below come from Figures 7 and 8 of the paper. Each image is paired with its intensity surface. The red boxes mark target regions and the blue ellipses highlight background responses in the original figures. The MATLAB viewer displays full frames without annotations.

### Textured terrain

In this frame from Hui’s `data22` sequence, the tree line and surrounding terrain produce scattered peaks in the comparison maps. MDGDet leaves a distinct peak at the target location.

| Input | IPT | ECA-STT | UIUNet | **MDGDet** |
|:---:|:---:|:---:|:---:|:---:|
| ![Infrared terrain scene](assets/results/seq3-input.png) | ![IPT response over terrain](assets/results/seq3-ipt.png) | ![ECA-STT response along the tree line](assets/results/seq3-eca.png) | ![UIUNet response over terrain](assets/results/seq3-uiunet.png) | ![MDGDet isolates a small target in the terrain](assets/results/seq3-mdgdet.png) |

*Selected panels from Figure 7, sequence 3.*

### Urban skyline

The target in this frame from SIRSTD’s `IR_47` sequence appears above a row of buildings. The IPT and ECA-STT maps retain parts of the skyline. MDGDet suppresses the rooftop edges while preserving a compact response in the sky.

| Input | IPT | ECA-STT | UIUNet | **MDGDet** |
|:---:|:---:|:---:|:---:|:---:|
| ![Infrared skyline scene](assets/results/seq4-input.png) | ![IPT response along the rooftops](assets/results/seq4-ipt.png) | ![ECA-STT response along the skyline](assets/results/seq4-eca.png) | ![UIUNet response above the buildings](assets/results/seq4-uiunet.png) | ![MDGDet isolates the target above the skyline](assets/results/seq4-mdgdet.png) |

*Selected panels from Figure 8, sequence 4.*

## Project structure

```text
MDGDet_upload/
├── README.md
├── MDGDet/
│   ├── MDGDet.m                     # Main entry point
│   └── Func/
│       ├── constructTensor.m        # Load and stack consecutive frames
│       ├── twist.m                  # Rearrange the tensor modes
│       ├── untwist.m                # Restore the original frame layout
│       ├── structureTensorEigenvalues.m
│       ├── targetSaliencyMap.m      # Compute the geometric coherence prior
│       ├── initializeTarget.m       # Estimate the initial target response
│       ├── MDGDetSolver.m           # Alternate the model updates
│       ├── updateA.m                # Update the factor matrix
│       ├── updateB.m                # Update the coefficient tensor
│       ├── updateT.m                # Update the sparse target tensor
│       ├── directionalOperators.m
│       ├── directionalWeights.m
│       ├── shrink21.m               # Group shrinkage
│       ├── softThreshold.m          # Elementwise shrinkage
│       ├── showResults.m            # Open the MATLAB viewer
│       ├── changeFrame.m
│       ├── stepFrame.m
│       └── keyPress.m
├── seq5/                            # Sample infrared frames
└── assets/
    └── results/                     # Comparison panels from the paper
```

## Run the MATLAB demo

The demo requires MATLAB with Image Processing Toolbox. The [entry point](MDGDet/MDGDet.m) adds [Func](MDGDet/Func/) to the MATLAB search path automatically. From the repository root, run the following commands.

```matlab
cd MDGDet
[T, Out] = MDGDet();
```

The [sample folder](seq5/) contains a short clip from `IR_47`, the urban sequence shown above. Use the slider or the arrow keys to step through the original frames and the corresponding target responses.

### Use your own sequence

Pass a folder of consecutively numbered images or an array of grayscale or RGB frames.

```matlab
[T, Out] = MDGDet('path/to/frames');
[T, Out] = MDGDet(D);  % H x W x F grayscale or H x W x 3 x F RGB
```

The [initialization](MDGDet/Func/initializeTarget.m) uses temporal variation across the input frames. The [solver](MDGDet/Func/MDGDetSolver.m) then alternates between updating the target and the background factors. The function returns the signed target tensor `T` in height × width × frame order. The viewer displays positive responses on a common grayscale scale.
