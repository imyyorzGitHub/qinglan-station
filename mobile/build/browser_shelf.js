// For personal stand-alone play only. No SDK, authentication, network,
// storage probes or temporary writes. The game validates before writing.
(p => {
    try {
        const store = window.localStorage;
        if (!store) return false;
        const name = 'windbell.tide.browser.v1';
        p.api = {
            getStorage({key}) {
                if (key !== p.key) throw Error("手记页码不对");
                return {data: store.getItem(name)};
            },
            setStorage({key, data}) {
                if (key !== p.key || typeof data !== "string") throw Error("手记缺页");
                store.setItem(name, data);
                return {errMsg: "setStorage:ok"};
            }
        };
        return true;
    } catch (ignored) {
        return false;
    }
})
