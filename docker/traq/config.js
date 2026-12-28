// @ts-check
// IceStore: search (Elasticsearch) and calls (LiveKit) are not part of this
// app, so their buttons are off.
;(() => {
  const config = {
    enableQall: false,
    enableSearch: false,
    isRootChannelSelectableAsParentChannel: true
  }

  self.traQConfig = config
})()
