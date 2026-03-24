// @ts-nocheck

let currentBrightness = 50;

const Brightness = {
  setValue(value: number): void {
    currentBrightness = value;
  },
  getValue(): number {
    return currentBrightness;
  }
};

export default Brightness;
