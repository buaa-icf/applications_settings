// @ts-nocheck

const Updater = {
  getRestorer() {
    return {
      factoryReset(): Promise<void> {
        return Promise.resolve();
      }
    };
  }
};

export default Updater;
