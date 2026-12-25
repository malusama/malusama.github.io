// cheerio-select 2 and css-select 5 expect the node predicates moved out of domutils in v4.
export * from 'domutils-upstream';
export { hasChildren, isCDATA, isComment, isDocument, isTag, isText } from 'domhandler';
export const findOneChild = (test, nodes) => nodes.find(test);
