package nextui.data;

import tink.core.Promise;

/** Options for DataSource: row identity, page size and optional remote loader. */
typedef DataSourceOptions<T> = {
	?rowKey:T->String,
	?pageSize:Int,
	?loader:DataSourceRequest<T>->Promise<DataSourceResult<T>>
}
