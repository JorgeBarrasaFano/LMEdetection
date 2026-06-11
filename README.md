# MATLAB Code for Matollini et al. (2026)

This repository contains the MATLAB code used in the study:

**Matollini et al. (2026)**.

## Repository Structure

### A_cellDispCalc

Contains the code used to measure tissue displacements from brightfield microscopy images. The workflow relies on the open-source image registration toolbox **Elastix**, which is included in this repository.

### B_detectingLMEs

Contains the code used to detect Local Mechanical Events (LMEs) and calcium (Ca²⁺) waves from image data.

## Requirements

The code was developed and tested in MATLAB and requires the following toolboxes:

* Image Processing Toolbox
* Computer Vision Toolbox
* DipImage

In addition, the Elastix toolbox is included in this repository and does not require a separate installation. So far only compatible with Windows systems.

## Installation

1. Clone or download this repository.
2. Add the repository folders and subfolders to the MATLAB path.
3. Install DipImage and ensure it is accessible from MATLAB.
4. Verify that the required MATLAB toolboxes are installed.

## Citation

If you use this code in your research, please cite:

*Matollini et al. (2026).*
