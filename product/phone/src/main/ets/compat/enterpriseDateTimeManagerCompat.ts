// @ts-nocheck

const dateTimeManager = {
  isModifyDateTimeDisallowed(_want: Object | null): Promise<boolean> {
    return Promise.resolve(false);
  }
};

export default dateTimeManager;
